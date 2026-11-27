<#
.SYNOPSIS
  Reads a live SQL Server database (read-only) and writes a full, idempotent T-SQL script:
  tables, columns, defaults, PK/unique/check constraints, indexes, foreign keys, plus
  reference/seed data for the lookup tables.

.DESCRIPTION
  Only SELECT statements against the catalog views and the reference tables are issued.
  The connection string is read from the DB_CONNECTION_STRING environment variable so
  credentials are never written to the script or the repo.

.EXAMPLE
  $env:DB_CONNECTION_STRING = "Server=...;Database=...;User Id=...;Password=...;Encrypt=True;TrustServerCertificate=True;"
  pwsh -File tools/db-script/generate-full-script.ps1 -OutFile artifacts/db/05-full-schema-and-reference-data.sql
#>
[CmdletBinding()]
param(
    [string]$OutFile = (Join-Path $PSScriptRoot "..\..\artifacts\db\05-full-schema-and-reference-data.sql"),
    [string[]]$DataTables = @(
        "__EFMigrationsHistory", "Countries", "Provinces", "Districts", "Permissions",
        "Roles", "RolePermissions", "UnitOfMeasures", "StateTransitions"
    )
)

$ErrorActionPreference = "Stop"
$cs = $env:DB_CONNECTION_STRING
if ([string]::IsNullOrWhiteSpace($cs)) { throw "Set DB_CONNECTION_STRING first." }

Add-Type -AssemblyName System.Data
$conn = New-Object System.Data.SqlClient.SqlConnection $cs
$conn.Open()

function Get-Rows([string]$sql) {
    $cmd = $conn.CreateCommand()
    $cmd.CommandText = $sql
    $cmd.CommandTimeout = 300
    $dt = New-Object System.Data.DataTable
    $dt.Load($cmd.ExecuteReader())
    return , $dt
}

function Q([string]$name) { return "[" + $name.Replace("]", "]]") + "]" }

function Format-Type($r) {
    $t = [string]$r.typ
    switch ($t) {
        { $_ -in "nvarchar", "nchar" } {
            $len = [int]$r.max_length
            $l = if ($len -eq -1) { "max" } else { [string]($len / 2) }
            return "$t($l)"
        }
        { $_ -in "varchar", "char", "varbinary", "binary" } {
            $len = [int]$r.max_length
            $l = if ($len -eq -1) { "max" } else { [string]$len }
            return "$t($l)"
        }
        { $_ -in "decimal", "numeric" } { return "$t($($r.precision),$($r.scale))" }
        { $_ -in "datetime2", "datetimeoffset", "time" } { return "$t($($r.scale))" }
        "timestamp" { return "rowversion" }
        default { return $t }
    }
}

function Format-Value($v) {
    if ($v -is [System.DBNull] -or $null -eq $v) { return "NULL" }
    switch ($v.GetType().Name) {
        "String" { return "N'" + $v.Replace("'", "''") + "'" }
        "Boolean" { return $(if ($v) { "1" } else { "0" }) }
        "Guid" { return "'" + $v.ToString() + "'" }
        "DateTime" { return "'" + $v.ToString("yyyy-MM-ddTHH:mm:ss.fffffff") + "'" }
        "DateTimeOffset" { return "'" + $v.ToString("yyyy-MM-ddTHH:mm:ss.fffffffzzz") + "'" }
        "TimeSpan" { return "'" + $v.ToString("c") + "'" }
        "Byte[]" { return "0x" + (($v | ForEach-Object { $_.ToString("X2") }) -join "") }
        default { return [System.Convert]::ToString($v, [System.Globalization.CultureInfo]::InvariantCulture) }
    }
}

$sb = New-Object System.Text.StringBuilder
function Emit([string]$line = "") { [void]$sb.AppendLine($line) }

$dbName = (Get-Rows "SELECT DB_NAME() AS n").Rows[0].n
Emit "-- ============================================================================"
Emit "--  Full schema + reference data script"
Emit "--  Source database : $dbName (read-only snapshot)"
Emit ("--  Generated (UTC) : " + [DateTime]::UtcNow.ToString("yyyy-MM-dd HH:mm:ss"))
Emit "--  Idempotent: every object is created only if it does not exist."
Emit "--  Reference data tables: $($DataTables -join ', ')"
Emit "--  User, session, audit, media and catalogue rows are intentionally NOT included;"
Emit "--  catalogue/content are loaded by CatalogueSeeder / ContentSeeder on API boot."
Emit "-- ============================================================================"
Emit "SET NOCOUNT ON;"
Emit "SET XACT_ABORT ON;"
Emit "GO"
Emit

# ---------------------------------------------------------------- metadata
$cols = (Get-Rows @"
SELECT SCHEMA_NAME(t.schema_id) AS sch, t.name AS tbl, t.object_id, c.column_id, c.name AS col,
       TYPE_NAME(c.user_type_id) AS typ, c.max_length, c.precision, c.scale, c.is_nullable,
       c.is_identity, c.is_computed,
       CONVERT(bigint, ic.seed_value) AS seed, CONVERT(bigint, ic.increment_value) AS inc,
       cc.definition AS compdef, cc.is_persisted,
       dc.name AS dfname, dc.definition AS dfdef
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
LEFT JOIN sys.identity_columns ic ON ic.object_id = c.object_id AND ic.column_id = c.column_id
LEFT JOIN sys.computed_columns cc ON cc.object_id = c.object_id AND cc.column_id = c.column_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id AND dc.parent_column_id = c.column_id
WHERE t.is_ms_shipped = 0
ORDER BY t.name, c.column_id
"@).Rows

$idx = (Get-Rows @"
SELECT i.object_id, i.index_id, i.name AS idxname, i.type_desc, i.is_unique, i.is_primary_key,
       i.is_unique_constraint, i.filter_definition, ic.key_ordinal, ic.is_descending_key,
       ic.is_included_column, ic.index_column_id, col.name AS colname
FROM sys.indexes i
JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns col ON col.object_id = ic.object_id AND col.column_id = ic.column_id
WHERE i.type > 0 AND OBJECTPROPERTY(i.object_id, 'IsUserTable') = 1
ORDER BY i.object_id, i.index_id, ic.is_included_column, ic.key_ordinal, ic.index_column_id
"@).Rows

$fks = (Get-Rows @"
SELECT fk.name AS fkname, SCHEMA_NAME(pt.schema_id) AS psch, pt.name AS ptbl,
       SCHEMA_NAME(rt.schema_id) AS rsch, rt.name AS rtbl,
       fk.delete_referential_action_desc AS dela, fk.update_referential_action_desc AS upda,
       fkc.constraint_column_id, pc.name AS pcol, rc.name AS rcol
FROM sys.foreign_keys fk
JOIN sys.tables pt ON pt.object_id = fk.parent_object_id
JOIN sys.tables rt ON rt.object_id = fk.referenced_object_id
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
JOIN sys.columns pc ON pc.object_id = fkc.parent_object_id AND pc.column_id = fkc.parent_column_id
JOIN sys.columns rc ON rc.object_id = fkc.referenced_object_id AND rc.column_id = fkc.referenced_column_id
ORDER BY ptbl, fk.name, fkc.constraint_column_id
"@).Rows

$checks = (Get-Rows @"
SELECT cc.name AS ckname, SCHEMA_NAME(t.schema_id) AS sch, t.name AS tbl, cc.definition AS def
FROM sys.check_constraints cc JOIN sys.tables t ON t.object_id = cc.parent_object_id
ORDER BY t.name, cc.name
"@).Rows

$tables = $cols | Group-Object -Property tbl | Sort-Object Name
$idxByObj = $idx | Group-Object -Property object_id -AsHashTable -AsString
$checksByTbl = $checks | Group-Object -Property tbl -AsHashTable -AsString

function Get-IndexList($objectId) {
    $key = [string]$objectId
    if (-not $idxByObj.ContainsKey($key)) { return @() }
    $idxByObj[$key] | Group-Object -Property index_id | Sort-Object { [int]$_.Name }
}

# ---------------------------------------------------------------- tables
Emit "-- ---------------------------------------------------------------- TABLES"
foreach ($tg in $tables) {
    $rows = @($tg.Group)
    $sch = $rows[0].sch
    $tbl = $rows[0].tbl
    $objId = $rows[0].object_id
    $full = (Q $sch) + "." + (Q $tbl)
    Emit "IF OBJECT_ID(N'$($full.Replace("'", "''"))', N'U') IS NULL"
    Emit "BEGIN"
    Emit "    CREATE TABLE $full ("

    $defs = New-Object System.Collections.Generic.List[string]
    foreach ($r in $rows) {
        if ($r.is_computed -eq $true) {
            $p = if ($r.is_persisted -eq $true) { " PERSISTED" } else { "" }
            $defs.Add("        $(Q $r.col) AS $($r.compdef)$p")
            continue
        }
        $line = "        $(Q $r.col) $(Format-Type $r)"
        if ($r.is_identity -eq $true) { $line += " IDENTITY($($r.seed),$($r.inc))" }
        $line += $(if ($r.is_nullable -eq $true) { " NULL" } else { " NOT NULL" })
        if ($r.dfname -isnot [System.DBNull] -and $r.dfname) {
            $line += " CONSTRAINT $(Q $r.dfname) DEFAULT $($r.dfdef)"
        }
        $defs.Add($line)
    }

    foreach ($ig in (Get-IndexList $objId)) {
        $first = $ig.Group[0]
        if ($first.is_primary_key -eq $true -or $first.is_unique_constraint -eq $true) {
            $kind = if ($first.is_primary_key -eq $true) { "PRIMARY KEY" } else { "UNIQUE" }
            $clu = if ($first.type_desc -eq "CLUSTERED") { "CLUSTERED" } else { "NONCLUSTERED" }
            $keyCols = @($ig.Group | Where-Object { $_.is_included_column -ne $true } | ForEach-Object {
                    (Q $_.colname) + $(if ($_.is_descending_key -eq $true) { " DESC" } else { "" })
                })
            $defs.Add("        CONSTRAINT $(Q $first.idxname) $kind $clu ($($keyCols -join ', '))")
        }
    }

    if ($checksByTbl -and $checksByTbl.ContainsKey([string]$tbl)) {
        foreach ($ck in $checksByTbl[[string]$tbl]) {
            $defs.Add("        CONSTRAINT $(Q $ck.ckname) CHECK $($ck.def)")
        }
    }

    Emit ($defs -join ",`r`n")
    Emit "    );"
    Emit "END"
    Emit "GO"
    Emit
}

# ---------------------------------------------------------------- indexes
Emit "-- ---------------------------------------------------------------- INDEXES"
foreach ($tg in $tables) {
    $rows = @($tg.Group)
    $sch = $rows[0].sch
    $tbl = $rows[0].tbl
    $objId = $rows[0].object_id
    $full = (Q $sch) + "." + (Q $tbl)
    foreach ($ig in (Get-IndexList $objId)) {
        $first = $ig.Group[0]
        if ($first.is_primary_key -eq $true -or $first.is_unique_constraint -eq $true) { continue }
        $uniq = if ($first.is_unique -eq $true) { "UNIQUE " } else { "" }
        $clu = if ($first.type_desc -eq "CLUSTERED") { "CLUSTERED" } else { "NONCLUSTERED" }
        $keyCols = @($ig.Group | Where-Object { $_.is_included_column -ne $true } | ForEach-Object {
                (Q $_.colname) + $(if ($_.is_descending_key -eq $true) { " DESC" } else { "" })
            })
        $incCols = @($ig.Group | Where-Object { $_.is_included_column -eq $true } | ForEach-Object { Q $_.colname })
        $stmt = "CREATE ${uniq}${clu} INDEX $(Q $first.idxname) ON $full ($($keyCols -join ', '))"
        if ($incCols.Count -gt 0) { $stmt += " INCLUDE ($($incCols -join ', '))" }
        if ($first.filter_definition -isnot [System.DBNull] -and $first.filter_definition) {
            $stmt += " WHERE $($first.filter_definition)"
        }
        Emit "IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'$($first.idxname.Replace("'", "''"))' AND object_id = OBJECT_ID(N'$($full.Replace("'", "''"))'))"
        Emit "    $stmt;"
        Emit "GO"
    }
}
Emit

# ---------------------------------------------------------------- foreign keys
Emit "-- ---------------------------------------------------------------- FOREIGN KEYS"
foreach ($fg in ($fks | Group-Object -Property fkname)) {
    $g = @($fg.Group)
    $f = $g[0]
    $pfull = (Q $f.psch) + "." + (Q $f.ptbl)
    $rfull = (Q $f.rsch) + "." + (Q $f.rtbl)
    $pc = ($g | ForEach-Object { Q $_.pcol }) -join ", "
    $rc = ($g | ForEach-Object { Q $_.rcol }) -join ", "
    $stmt = "ALTER TABLE $pfull ADD CONSTRAINT $(Q $f.fkname) FOREIGN KEY ($pc) REFERENCES $rfull ($rc)"
    if ($f.dela -ne "NO_ACTION") { $stmt += " ON DELETE " + $f.dela.Replace("_", " ") }
    if ($f.upda -ne "NO_ACTION") { $stmt += " ON UPDATE " + $f.upda.Replace("_", " ") }
    Emit "IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'$($f.fkname.Replace("'", "''"))')"
    Emit "    $stmt;"
    Emit "GO"
}
Emit

# ---------------------------------------------------------------- reference data
Emit "-- ---------------------------------------------------------------- REFERENCE DATA"
foreach ($name in $DataTables) {
    $tg = $tables | Where-Object { $_.Name -eq $name }
    if (-not $tg) { continue }
    $rows = @($tg.Group)
    $sch = $rows[0].sch
    $full = (Q $sch) + "." + (Q $name)
    $insertCols = @($rows | Where-Object { $_.is_computed -ne $true -and $_.typ -ne "timestamp" })
    $colList = ($insertCols | ForEach-Object { Q $_.col }) -join ", "
    $hasIdentity = @($insertCols | Where-Object { $_.is_identity -eq $true }).Count -gt 0

    $data = (Get-Rows "SELECT $colList FROM $full").Rows
    if ($data.Count -eq 0) { continue }

    Emit "-- $name ($($data.Count) rows)"
    Emit "IF NOT EXISTS (SELECT 1 FROM $full)"
    Emit "BEGIN"
    if ($hasIdentity) { Emit "    SET IDENTITY_INSERT $full ON;" }

    $batch = New-Object System.Collections.Generic.List[string]
    $flush = {
        if ($batch.Count -gt 0) {
            Emit "    INSERT INTO $full ($colList) VALUES"
            Emit ($batch -join ",`r`n")
            Emit "    ;"
            $batch.Clear()
        }
    }
    foreach ($row in $data) {
        $vals = foreach ($c in $insertCols) { Format-Value $row[$c.col] }
        $batch.Add("        (" + ($vals -join ", ") + ")")
        if ($batch.Count -ge 200) { & $flush }
    }
    & $flush

    if ($hasIdentity) { Emit "    SET IDENTITY_INSERT $full OFF;" }
    Emit "END"
    Emit "GO"
    Emit
}

$conn.Close()

$outPath = [System.IO.Path]::GetFullPath($OutFile)
New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
[System.IO.File]::WriteAllText($outPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Wrote $outPath ($([Math]::Round($sb.Length / 1KB, 1)) KB, $($tables.Count) tables)"
