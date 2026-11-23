<#
.SYNOPSIS
  Full ApparelDotz rebrand database reset + reseed for LocalDB Stockpile_Dev.

.DESCRIPTION
  1. Ensures apparel seed datasets exist (catalogue.json, media-manifest.json, articles.json).
  2. Drops LocalDB database Stockpile_Dev (full wipe) OR runs the soft SQL reset.
  3. Starts Stockpile.Api once with Database:AutoMigrate=true so EF migrations +
     DbSeeder / CatalogueSeeder / ContentSeeder load the apparel sample.

.PARAMETER Soft
  If set, does not DROP the database — runs artifacts/db/04-appareldotz-rebrand-reset.sql
  instead (keeps users/orgs). Default is a full DROP + recreate.

.PARAMETER SkipApi
  Only reset data; do not start the API to reseed.

.EXAMPLE
  pwsh -File tools/appareldotz-rebrand/reset-and-reseed.ps1
#>
[CmdletBinding()]
param(
    [switch]$Soft,
    [switch]$SkipApi,
    [string]$ServerInstance = "(localdb)\MSSQLLocalDB",
    [string]$Database = "Stockpile_Dev"
)

$ErrorActionPreference = "Stop"
# This script lives in backend/tools/appareldotz-rebrand — repo root is backend/
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
Set-Location $repoRoot

$catalogue = Join-Path $repoRoot "tools\catalogue-migrate\out\catalogue.json"
$manifest = Join-Path $repoRoot "tools\catalogue-migrate\out\media-manifest.json"
$articles = Join-Path $repoRoot "tools\content-migrate\out\articles.json"
$sqlReset = Join-Path $repoRoot "artifacts\db\04-appareldotz-rebrand-reset.sql"
$apiProject = Join-Path $repoRoot "src\Stockpile.Api\Stockpile.Api.csproj"

foreach ($required in @($catalogue, $articles, $sqlReset, $apiProject)) {
    if (-not (Test-Path $required)) {
        throw "Missing required file: $required"
    }
}

if (-not (Test-Path $manifest)) {
    Set-Content -Path $manifest -Value "[]`n" -Encoding utf8
    Write-Host "Created empty media-manifest.json"
}

Write-Host "ApparelDotz rebrand DB reset"
Write-Host "  Server   : $ServerInstance"
Write-Host "  Database : $Database"
Write-Host "  Mode     : $(if ($Soft) { 'soft SQL reset' } else { 'DROP + recreate' })"

if ($Soft) {
    sqlcmd -S $ServerInstance -d $Database -E -f 65001 -b -i $sqlReset
    if ($LASTEXITCODE -ne 0) { throw "sqlcmd soft reset failed ($LASTEXITCODE)" }
}
else {
    $dropSql = @"
IF DB_ID(N'$Database') IS NOT NULL
BEGIN
    ALTER DATABASE [$Database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [$Database];
END
"@
    $dropFile = Join-Path $env:TEMP "appareldotz-drop-$Database.sql"
    Set-Content -Path $dropFile -Value $dropSql -Encoding utf8
    sqlcmd -S $ServerInstance -E -b -i $dropFile
    if ($LASTEXITCODE -ne 0) { throw "sqlcmd DROP failed ($LASTEXITCODE)" }
    Remove-Item $dropFile -Force -ErrorAction SilentlyContinue
    Write-Host "Dropped $Database (if it existed)."
}

if ($SkipApi) {
    Write-Host "SkipApi set — start the API with Database__AutoMigrate=true to reseed."
    exit 0
}

Write-Host "Starting API once to migrate + seed ApparelDotz sample..."
$env:Database__AutoMigrate = "true"
$env:ASPNETCORE_ENVIRONMENT = "Development"

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "dotnet"
$psi.Arguments = "run --project `"$apiProject`" --no-launch-profile"
$psi.WorkingDirectory = $repoRoot
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.CreateNoWindow = $true
$psi.Environment["Database__AutoMigrate"] = "true"
$psi.Environment["ASPNETCORE_ENVIRONMENT"] = "Development"

$proc = [System.Diagnostics.Process]::Start($psi)
$deadline = (Get-Date).AddMinutes(4)
$seeded = $false
while (-not $proc.HasExited -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    try {
        $live = Invoke-WebRequest -Uri "http://localhost:5080/api/v1/health/live" -UseBasicParsing -TimeoutSec 2
        if ($live.StatusCode -eq 200) {
            $seeded = $true
            break
        }
    }
    catch {
        # still booting
    }
}

if (-not $seeded) {
    if (-not $proc.HasExited) { $proc.Kill() }
    $err = $proc.StandardError.ReadToEnd()
    $out = $proc.StandardOutput.ReadToEnd()
    Write-Host $out
    Write-Host $err
    throw "API did not become healthy in time — check seed errors above."
}

Write-Host "API healthy — apparel seed applied. Stopping one-shot process..."
try {
    $proc.Kill()
    $proc.WaitForExit(15000) | Out-Null
}
catch { }

Write-Host "Done. Re-run: dotnet run --project src/Stockpile.Api"
Write-Host "Verify: GET /api/v1/catalog/categories  (expect fabric, trims, packing, ...)"
