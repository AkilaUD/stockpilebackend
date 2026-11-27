# ApparelDotz rebrand — database reset

Use these scripts after the ApparelDotz catalogue/content seed files are in place.

## Datasets (in this backend repo)

| File | Role |
|---|---|
| `tools/catalogue-migrate/out/catalogue.json` | 13 apparel departments, 8 suppliers, 37 sample products (price on request) |
| `tools/catalogue-migrate/out/media-manifest.json` | `[]` (text-only sample; no product photos required) |
| `tools/content-migrate/out/articles.json` | 3 ApparelDotz editorial articles |

## What the soft reset clears

Catalogue, suppliers, content, subscription plans and orders/RFQs, plus the old units of
measure and every `MediaAssets` row harvested from the old storefront (`stockpile.lk`).
Users, organizations and roles are kept. The seeder then re-creates the apparel units
(yard, dozen, cone, roll, set ...), department attributes, supplier categories and
service areas.

## Full LocalDB wipe + reseed (recommended)

From the **backend** repo root:

```powershell
pwsh -File tools/appareldotz-rebrand/reset-and-reseed.ps1
```

This drops `Stockpile_Dev`, starts the API once with `Database__AutoMigrate=true`, lets EF migrate + seed, then stops.

## Soft reset (keep users / orgs)

```powershell
sqlcmd -S "(localdb)\MSSQLLocalDB" -d Stockpile_Dev -E -f 65001 -i artifacts/db/04-appareldotz-rebrand-reset.sql
pwsh -File tools/appareldotz-rebrand/reset-and-reseed.ps1 -Soft
```

Or after the SQL file alone, restart the API with migrate enabled:

```powershell
$env:Database__AutoMigrate = "true"
dotnet run --project src/Stockpile.Api
```

## Hosted SQL

Run [`artifacts/db/04-appareldotz-rebrand-reset.sql`](../../artifacts/db/04-appareldotz-rebrand-reset.sql) against the hosted database, deploy the new seed JSON beside the API, then restart the site so CatalogueSeeder / ContentSeeder / plan seed run.
