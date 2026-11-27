using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Stockpile.Domain.Entities.Catalogue;
using Stockpile.Domain.Entities.Media;
using Stockpile.Domain.Entities.Platform;
using Stockpile.Domain.Enums;
using Stockpile.Domain.StateMachines;
using Stockpile.Infrastructure.Persistence;

namespace Stockpile.Api.Persistence;

/// <summary>
/// Task 2E — catalogue migration seeder (implementation-plan §2E). Reads the
/// auditable harvest record (<c>tools/catalogue-migrate/out/catalogue.json</c>
/// + <c>media-manifest.json</c>) and loads it into Stockpile_Dev. Idempotent:
/// a <see cref="SystemSetting"/> marker records the dataset hash — a matching
/// marker skips the whole pass on boot; a changed dataset with rows already
/// present refuses to boot with a loud operator message instead of a silent
/// mix. Media bytes are copied once into the platform storage root
/// (<c>Storage:Root</c> → <c>originals/catalogue/</c>, gitignored) and every
/// append-only ledger (price history, stock adjustments) gets an honest
/// baseline row — nothing is invented to fill a gap.
/// </summary>
internal static class CatalogueSeeder
{
    /// <summary>Marker key; the value is the SHA-256 of <c>catalogue.json</c>.</summary>
    private const string MarkerKey = "catalogue.seeded.v3";

    /// <summary>
    /// JSON binding for the harvest records: the files are camelCase and record
    /// constructor parameters are PascalCase, and STJ's default constructor
    /// binding is case-sensitive — without this every record deserializes to
    /// nulls (silent data loss that only surfaces at insert time).
    /// </summary>
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
    };

    public static async Task SeedAsync(
        IServiceProvider services,
        CancellationToken cancellationToken)
    {
        using IServiceScope scope = services.CreateScope();
        StockpileDbContext db = scope.ServiceProvider.GetRequiredService<StockpileDbContext>();
        IConfiguration configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        IWebHostEnvironment environment = scope.ServiceProvider.GetRequiredService<IWebHostEnvironment>();

        string datasetPath = ResolveDatasetPath(configuration, environment.ContentRootPath);
        (CatalogueDataset dataset, string datasetHash) = await LoadDatasetAsync(datasetPath, cancellationToken);

        // Idempotency gate: matching marker → the rows are converged, so only the
        // media bytes are re-checked. The storage root is not part of the
        // database: when it is replaced, wiped or repointed after the seed (the
        // documented failure mode when it is not a persistent, external folder)
        // the marker still matches, no seed runs, and every asset answers 404
        // for the life of the deployment. A stale marker with rows already
        // present is an operator error: reset the Dev database and re-seed,
        // never silently overwrite half of a live-looking catalogue.
        SystemSetting? marker = await db.SystemSettings.FindAsync([MarkerKey], cancellationToken);
        bool hasCatalogueRows = await db.Categories.AnyAsync(cancellationToken);
        if (marker is not null && marker.Value == datasetHash)
        {
            await EnsureMediaBytesAsync(services, cancellationToken);
            return;
        }
        if (marker is not null && hasCatalogueRows)
        {
            throw new InvalidOperationException(
                $"Catalogue seed marker '{MarkerKey}' is stale (dataset changed on disk) but catalogue "
                + "rows already exist. Reset the Stockpile_Dev database (drop/recreate) and re-seed; "
                + "the seeder never merges over migrated rows.");
        }
        if (marker is null && hasCatalogueRows)
        {
            throw new InvalidOperationException(
                $"Catalogue rows exist without a seed marker '{MarkerKey}'. Reset the Stockpile_Dev "
                + "database and re-seed; partial migrations must not boot.");
        }

        await SeedCoreAsync(db, configuration, environment, dataset, datasetHash, cancellationToken);
    }

    /// <summary>
    /// Re-ensures the storage root holds a byte for every <see cref="MediaAsset"/>
    /// row, copying the missing ones back from the harvest media folder when it
    /// is still deployed.
    /// <para>
    /// The seeding pass is marker-gated, so it runs at most once per dataset —
    /// but the storage root is not part of the database. A root that is replaced,
    /// wiped or repointed after the seed (the documented failure mode when it is
    /// not a persistent, external folder) leaves the marker matching: no seed
    /// runs, no byte is ever re-copied, and every asset answers 404 for the life
    /// of the deployment. Re-checking on every boot makes the root self-healing,
    /// at one stat per asset when it is already complete.
    /// </para>
    /// <para>
    /// The database, not the harvest manifest, decides what must exist: the
    /// manifest and the source media may both be pruned after the first seed
    /// (deployment guide §2), and the repair must still detect a root that was
    /// emptied later. Called from <see cref="SeedAsync"/> on the marker-matches
    /// path; a fresh seed copies the bytes itself.
    /// </para>
    /// </summary>
    /// <returns>How many bytes were restored and how many could not be.</returns>
    internal static async Task<MediaRestoreReport> EnsureMediaBytesAsync(
        IServiceProvider services,
        CancellationToken cancellationToken = default)
    {
        using IServiceScope scope = services.CreateScope();
        StockpileDbContext db = scope.ServiceProvider.GetRequiredService<StockpileDbContext>();
        IConfiguration configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();
        IWebHostEnvironment environment = scope.ServiceProvider.GetRequiredService<IWebHostEnvironment>();

        List<string> storageKeys = await db.MediaAssets
            .AsNoTracking()
            .Select(asset => asset.StorageKey)
            .ToListAsync(cancellationToken);

        string catalogueDir = Path.Combine(OriginalsRoot(configuration, environment), "catalogue");
        Directory.CreateDirectory(catalogueDir);

        string mediaSourceDir = Path.Combine(
            Path.GetDirectoryName(ResolveDatasetPath(configuration, environment.ContentRootPath))
                ?? throw new InvalidOperationException("Cannot locate the harvest output directory."),
            "media");

        MediaRestoreReport report = RestoreMissingBytes(mediaSourceDir, catalogueDir, storageKeys);
        if (report.Copied > 0 || report.MissingSources > 0)
        {
            ILogger logger = scope.ServiceProvider
                .GetRequiredService<ILoggerFactory>()
                .CreateLogger(typeof(CatalogueSeeder).FullName!);
            if (report.Copied > 0)
            {
                CatalogueStorageLog.Restored(logger, report.Copied, catalogueDir);
            }

            if (report.MissingSources > 0)
            {
                CatalogueStorageLog.Unavailable(logger, report.MissingSources);
            }
        }

        return report;
    }

    /// <summary>
    /// Copies every storage key the root does not hold from the harvest media
    /// folder. The exported name of a harvest file IS its storage key, so no
    /// manifest is needed. Pure filesystem work, so the repair itself is
    /// testable without a host.
    /// </summary>
    internal static MediaRestoreReport RestoreMissingBytes(
        string mediaSourceDir,
        string catalogueDir,
        IReadOnlyList<string> storageKeys)
    {
        int copied = 0;
        int missingSources = 0;

        foreach (string storageKey in storageKeys)
        {
            if (string.IsNullOrEmpty(storageKey))
                continue;

            string destination = Path.Combine(catalogueDir, storageKey);
            if (File.Exists(destination))
                continue;

            string source = Path.Combine(mediaSourceDir, storageKey);
            if (!File.Exists(source))
            {
                // Pruning the dataset's media folder after the first seed is
                // supported (deployment guide §2), so an unavailable source is
                // reported — never thrown, or the API would not boot — and only
                // the affected assets answer 404.
                missingSources++;
                continue;
            }

            File.Copy(source, destination);
            copied++;
        }

        return new MediaRestoreReport(copied, missingSources);
    }

    private static async Task SeedCoreAsync(
        StockpileDbContext db,
        IConfiguration configuration,
        IWebHostEnvironment environment,
        CatalogueDataset dataset,
        string datasetHash,
        CancellationToken ct)
    {
        string outDir = Path.GetDirectoryName(ResolveDatasetPath(configuration, environment.ContentRootPath))
            ?? throw new InvalidOperationException("Cannot locate the harvest output directory.");
        string manifestPath = Path.Combine(outDir, "media-manifest.json");
        List<MediaManifestEntry> manifest = [];
        if (File.Exists(manifestPath))
        {
            manifest = JsonSerializer.Deserialize<List<MediaManifestEntry>>(
                await File.ReadAllTextAsync(manifestPath, ct), JsonOptions) ?? [];
        }
        else if (dataset.Products.Any(p => (p.Images?.Count ?? 0) > 0))
        {
            throw new InvalidOperationException(
                $"Harvest media manifest missing at '{manifestPath}' — run harvest.mjs first, "
                + "or ship an empty media-manifest.json ([]) for text-only apparel samples.");
        }

        DateTime seededAt = DateTime.UtcNow;

        await using var transaction = await db.Database.BeginTransactionAsync(ct);

        // ---- 1. Media bytes + MediaAsset rows (content-addressed, deduped) --
        string originalsRoot = OriginalsRoot(configuration, environment);
        string catalogueDir = Path.Combine(originalsRoot, "catalogue");
        Directory.CreateDirectory(catalogueDir);

        var mediaByKey = new Dictionary<string, MediaAsset>(StringComparer.Ordinal);
        foreach (MediaManifestEntry entry in manifest)
        {
            string storageKey = Path.GetFileName(entry.FileRelative);
            string source = Path.Combine(outDir, entry.FileRelative);
            string destination = Path.Combine(catalogueDir, storageKey);
            if (!File.Exists(source))
            {
                throw new InvalidOperationException(
                    $"Harvest media '{source}' is missing. Re-run harvest.mjs and try again — a "
                    + "catalogue must never boot with broken image references.");
            }

            if (File.Exists(destination))
            {
                // Idempotent: keep the existing copy when the size matches.
                if (new FileInfo(destination).Length != new FileInfo(source).Length)
                    File.Copy(source, destination, overwrite: true);
            }
            else
            {
                File.Copy(source, destination);
            }

            if (!mediaByKey.ContainsKey(storageKey))
            {
                mediaByKey[storageKey] = new MediaAsset
                {
                    StorageKey = storageKey,
                    OriginalFileName = Path.GetFileName(new Uri(entry.SourceUrl).AbsolutePath),
                    ContentType = entry.ContentType,
                    ByteSize = entry.ByteSize,
                    Sha256 = entry.Sha256,
                    ProvenanceSourceUrl = entry.SourceUrl,
                    ProvenanceRetrievedAt = entry.FetchedAt,
                    ProvenanceAuthorisation = entry.ProvenanceAuthorisation,
                    ProvenanceLicense = entry.Licence,
                    CreatedAt = seededAt,
                };
            }
        }
        db.MediaAssets.AddRange(mediaByKey.Values);

        // ---- 2. Reference rows: geography already seeded; brands/manufacturers --
        var brandsByCode = new Dictionary<string, Brand>(StringComparer.OrdinalIgnoreCase);
        var manufacturersByCode = new Dictionary<string, Manufacturer>(StringComparer.OrdinalIgnoreCase);
        foreach (string brandName in DistinctNames(dataset.Products, p => p.Brand))
        {
            string code = Slugify(brandName, 80);
            if (!brandsByCode.ContainsKey(code))
                brandsByCode[code] = new Brand { Code = code, Name = brandName };
        }
        foreach (string manufacturerName in DistinctNames(dataset.Products, p => p.Manufacturer))
        {
            string code = Slugify(manufacturerName, 80);
            if (!manufacturersByCode.ContainsKey(code))
                manufacturersByCode[code] = new Manufacturer { Code = code, Name = manufacturerName };
        }
        db.Brands.AddRange(brandsByCode.Values);
        db.Manufacturers.AddRange(manufacturersByCode.Values);

        // ---- 3. Units of measure --------------------------------------------
        // The unit code is unique across the platform, and units survive a soft
        // reset, so a code that already exists is never inserted twice. Units come
        // from the dataset's unit labels plus the standard apparel trade units, so
        // RFQs can always pick yards, dozens, cones and the like.
        HashSet<string> existingUnitCodes = (await db.UnitOfMeasures
                .Select(unit => unit.Code)
                .ToListAsync(ct))
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        var unitsByCode = new Dictionary<string, UnitOfMeasure>(StringComparer.OrdinalIgnoreCase);
        void AddUnit(UnitOfMeasure unit)
        {
            if (existingUnitCodes.Contains(unit.Code) || unitsByCode.ContainsKey(unit.Code))
                return;
            unitsByCode[unit.Code] = unit;
        }

        foreach (ProductRow product in dataset.Products)
        {
            string? label = ProductSpecValue(product, "unit of measure") ?? product.Unit;
            if (!string.IsNullOrWhiteSpace(label))
                AddUnit(UnitFromLabel(label));
        }
        foreach (UnitOfMeasure standard in StandardApparelUnits())
            AddUnit(standard);
        db.UnitOfMeasures.AddRange(unitsByCode.Values);

        // ---- 4. Attribute definitions (spec labels, shared across categories) --
        // Numeric apparel specs (GSM, width, MOQ, lead time) are typed so they can be
        // compared and sorted; everything else stays searchable text.
        var attributesByLabel = new Dictionary<string, AttributeDefinition>(StringComparer.Ordinal);
        foreach (ProductRow product in dataset.Products)
        {
            foreach (SpecRow spec in product.Specs)
            {
                if (string.IsNullOrWhiteSpace(spec.Label) || attributesByLabel.ContainsKey(spec.Label))
                    continue;
                bool numeric = NumericAttributeLabels.Contains(spec.Label);
                attributesByLabel[spec.Label] = new AttributeDefinition
                {
                    Code = Slugify(spec.Label, 80),
                    DisplayName = spec.Label,
                    DataType = numeric ? AttributeDataType.Number : AttributeDataType.Text,
                    Searchable = !numeric,
                };
            }
        }
        db.AttributeDefinitions.AddRange(attributesByLabel.Values);
        await db.SaveChangesAsync(ct);

        // ---- 5. Categories (materialized path; Slug = full path) ------------
        var categoriesByPath = new Dictionary<string, Category>(StringComparer.Ordinal);
        foreach (CategoryRow category in dataset.Categories.OrderBy(c => c.Path.Length).ThenBy(c => c.Path, StringComparer.Ordinal))
        {
            string? parentPath = ParentOf(category.Path);
            var entity = new Category
            {
                Slug = category.Path,
                Name = Truncate(category.Name, 160),
                NameSi = string.IsNullOrWhiteSpace(category.NameSi) ? null : Truncate(category.NameSi, 160),
                Description = Truncate(category.Description, 2000),
                MaterializedPath = category.Path,
                ParentId = parentPath is not null && categoriesByPath.TryGetValue(parentPath, out var parent)
                    ? parent.PublicId
                    : null,
                IconKey = category.Path.Split('/')[0],
                SortOrder = parentPath is not null && categoriesByPath.TryGetValue(parentPath, out var p)
                    ? categoriesByPath.Values.Count(v => v.ParentId == p.PublicId)
                    : categoriesByPath.Values.Count(v => v.ParentId is null),
                IsActive = true,
            };
            categoriesByPath[category.Path] = entity;
        }
        db.Categories.AddRange(categoriesByPath.Values);
        await db.SaveChangesAsync(ct);

        // ---- 6. Suppliers + public profiles --------------------------------
        var supplierBySlug = new Dictionary<string, Supplier>(StringComparer.Ordinal);
        foreach (SupplierRow supplier in dataset.Suppliers)
        {
            Guid? logoMediaId = supplier.LogoFile is { } logo
                && mediaByKey.TryGetValue(Path.GetFileName(logo), out var logoAsset)
                    ? logoAsset.PublicId
                    : null;

            var entity = new Supplier
            {
                Slug = Truncate(supplier.Slug, 160),
                DisplayName = Truncate(supplier.DisplayName, 200),
                // No Status here: the entity's declared default is
                // SupplierStatus.Active (the domain's landing state for a
                // vetted supplier), and X6/S10 forbids a direct workflow
                // assignment in this file.
                VerificationState = supplier.Verified ? VerificationState.Verified : VerificationState.Unverified,
                Story = supplier.About is { Length: > 0 } ? Truncate(supplier.About, 6000) : null,
                LogoMediaId = logoMediaId,
                CreatedAt = seededAt,
                Profile = new SupplierProfile
                {
                    Phone = Truncate(supplier.Phone, 30),
                    Email = Truncate(supplier.Email, 160),
                    Website = Truncate(supplier.Website, 300),
                    OperationAddress = Truncate(supplier.Location, 300),
                    Latitude = supplier.LatLng?.Lat,
                    Longitude = supplier.LatLng?.Lng,
                },
            };
            supplierBySlug[supplier.Slug] = entity;
        }
        foreach (Supplier supplier in supplierBySlug.Values)
            db.Suppliers.Add(supplier);
        await db.SaveChangesAsync(ct);

        // ---- 7. Products + price/stock/ledger/media children (chunked) -------
        // Children carry explicit ProductId (the domain has no navigation
        // properties; the store reads them through explicit joins).
        //
        // The migrated catalogue is LIVE data — every product arrived having
        // been submitted and platform-moderated. Its landing state comes from
        // the declared machine (X6/S10: no direct workflow assignment), walked
        // exactly as the platform would: PendingReview → Published on
        // product.moderate. Evaluated once; every record lands on the same
        // machine-issued state.
        var productMachine = new StateMachine<ProductStatus>(TransitionTables.Product.All);
        TransitionResult<ProductStatus> moderated =
            productMachine.Evaluate(ProductStatus.PendingReview, ProductStatus.Published, ActorContext.System, reason: null);
        if (!moderated.IsAllowed)
        {
            throw new InvalidOperationException(
                $"Seed products cannot reach {nameof(ProductStatus)}.{ProductStatus.Published} via the declared " +
                $"machine (result: {moderated.Kind}).");
        }

        ProductStatus seededProductStatus = moderated.Edge!.To;
        var rowAttributeIds = attributesByLabel.ToDictionary(kv => kv.Key, kv => kv.Value.PublicId);
        foreach (ProductRow[] chunk in dataset.Products.OrderBy(p => p.Slug, StringComparer.Ordinal).Chunk(250))
        {
            foreach (ProductRow product in chunk)
            {
                if (!supplierBySlug.TryGetValue(product.SupplierSlug, out var supplier))
                {
                    throw new InvalidOperationException(
                        $"Product '{product.Slug}' references unknown supplier '{product.SupplierSlug}'.");
                }

                string? categoryPath = product.CategoryPath.LastOrDefault()?.Slug;
                if (categoryPath is null || !categoriesByPath.TryGetValue(categoryPath, out var category))
                {
                    throw new InvalidOperationException(
                        $"Product '{product.Slug}' references unknown category '{categoryPath ?? "(none)"}'.");
                }

                PriceState priceState = PriceStateFrom(product.PriceState);
                decimal price = 0m;
                if (!string.IsNullOrWhiteSpace(product.Price)
                    && decimal.TryParse(
                        product.Price,
                        NumberStyles.AllowDecimalPoint,
                        CultureInfo.InvariantCulture,
                        out decimal parsedPrice))
                {
                    price = parsedPrice;
                }
                else
                {
                    // ApparelDotz sample seed ships PriceOnRequest / null amounts.
                    priceState = PriceState.OnRequest;
                }

                int? leadTime = ParseLeadingInt(ProductSpecValue(product, "lead time days"));
                Guid productId = Guid.CreateVersion7();

                var entity = new Product
                {
                    PublicId = productId,
                    SupplierId = supplier.PublicId,
                    CategoryId = category.PublicId,
                    ItemType = ItemType.PhysicalProduct,
                    Name = Truncate(product.Name, 300),
                    Slug = Truncate(product.Slug, 300),
                    Sku = Truncate(product.Sku, 100),
                    Status = seededProductStatus,
                    BrandId = product.Brand is { Length: > 0 }
                        ? brandsByCode.GetValueOrDefault(Slugify(product.Brand, 80))?.PublicId
                        : null,
                    ManufacturerId = product.Manufacturer is { Length: > 0 }
                        ? manufacturersByCode.GetValueOrDefault(Slugify(product.Manufacturer, 80))?.PublicId
                        : null,
                    Description = Truncate(product.Description, 8000),
                    CountryOfOriginCode = CountryCode(ProductSpecValue(product, "country of origin")),
                    LeadTimeDays = leadTime,
                    PublishedAt = seededAt,
                    CreatedAt = seededAt,
                };

                var children = new List<object>
                {
                    new ProductPrice
                    {
                        ProductId = productId,
                        CurrencyCode = string.IsNullOrWhiteSpace(product.Currency) ? "LKR" : product.Currency,
                        Amount = price,
                        PriceState = priceState,
                        EffectiveAt = seededAt,
                        IsPublic = priceState == PriceState.Public,
                    },
                    new ProductPriceHistory
                    {
                        ProductId = productId,
                        CurrencyCode = string.IsNullOrWhiteSpace(product.Currency) ? "LKR" : product.Currency,
                        PreviousAmount = price,
                        NewAmount = price,
                        ChangedAt = seededAt,
                        Reason = "Initial import from ApparelDotz apparel sample seed.",
                    },
                    new ProductStock
                    {
                        ProductId = productId,
                        IsStockTracked = false,
                        StockState = StockStateFrom(product.Availability),
                        OnHand = 0,
                    },
                    new StockAdjustment
                    {
                        ProductId = productId,
                        Delta = 0,
                        Reason = "Initial stock baseline from ApparelDotz apparel sample seed; not live-tracked.",
                        OccurredAt = seededAt,
                    },
                };

                var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (SpecRow spec in product.Specs)
                {
                    if (string.IsNullOrWhiteSpace(spec.Label) || string.IsNullOrWhiteSpace(spec.Value))
                        continue;
                    if (!seen.Add(spec.Label) || !rowAttributeIds.TryGetValue(spec.Label, out Guid attributeId))
                        continue;
                    decimal? numberValue = NumericAttributeLabels.Contains(spec.Label)
                        && decimal.TryParse(
                            spec.Value.Trim(),
                            NumberStyles.AllowDecimalPoint,
                            CultureInfo.InvariantCulture,
                            out decimal parsedNumber)
                            ? parsedNumber
                            : null;
                    children.Add(new ProductAttributeValue
                    {
                        ProductId = productId,
                        AttributeId = attributeId,
                        ValueText = Truncate(spec.Value, 600),
                        ValueNumber = numberValue,
                    });
                }

                var images = (product.Images ?? []).ToList();
                for (int index = 0; index < images.Count; index++)
                {
                    string? file = images[index].File;
                    if (file is null)
                        continue;
                    string key = Path.GetFileName(file);
                    if (!mediaByKey.TryGetValue(key, out var mediaAsset))
                    {
                        throw new InvalidOperationException(
                            $"Product '{product.Slug}' references media '{key}' missing from the manifest.");
                    }

                    children.Add(new ProductMedia
                    {
                        ProductId = productId,
                        MediaAssetId = mediaAsset.PublicId,
                        SortOrder = index,
                        IsPrimary = images[index].IsPrimary,
                        AltText = Truncate(product.Name, 300),
                    });
                }

                db.Products.Add(entity);
                db.AddRange(children);
            }

            await db.SaveChangesAsync(ct);
        }

        // ---- 7b. Category attribute schema, supplier categories, service areas --
        // RFQ matching scores suppliers by category overlap and district, so a
        // supplier with no SupplierCategory row would never receive a lead. Both
        // are derived from what the dataset already states: the categories a
        // supplier's products sit in, and the supplier's declared district.
        AddCategoryAttributes(db, dataset, categoriesByPath, attributesByLabel);
        AddSupplierCategories(db, dataset, supplierBySlug, categoriesByPath);
        await AddSupplierServiceAreasAsync(db, dataset, supplierBySlug, ct);
        await db.SaveChangesAsync(ct);

        // ---- 8. Marker + commit ---------------------------------------------
        SystemSetting? marker = await db.SystemSettings.FindAsync([MarkerKey], ct);
        if (marker is null)
            db.SystemSettings.Add(new SystemSetting { Key = MarkerKey, Value = datasetHash, ValueType = SettingValueType.String });
        else
            marker.Value = datasetHash;

        await db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);
    }

    // ---------------------------------------------------------------- helpers

    /// <summary>Spec labels stored as numbers so buyers can sort and compare them.</summary>
    private static readonly HashSet<string> NumericAttributeLabels = new(StringComparer.OrdinalIgnoreCase)
    {
        "GSM",
        "Width (cm)",
        "MOQ",
        "Lead Time Days",
    };

    /// <summary>Labels that describe the listing itself and are not useful as a buyer filter.</summary>
    private static readonly HashSet<string> NonFilterableLabels = new(StringComparer.OrdinalIgnoreCase)
    {
        "Unit Of Measure",
        "Brand",
    };

    /// <summary>
    /// Links each category to the attributes its products carry, so category pages
    /// can offer the right filters (composition for fabric, machine type for
    /// machines). Numeric attributes are sortable and comparable.
    /// </summary>
    private static void AddCategoryAttributes(
        StockpileDbContext db,
        CatalogueDataset dataset,
        Dictionary<string, Category> categoriesByPath,
        Dictionary<string, AttributeDefinition> attributesByLabel)
    {
        foreach (IGrouping<string, ProductRow> group in dataset.Products
                     .Where(p => p.CategoryPath.Count > 0)
                     .GroupBy(p => p.CategoryPath[^1].Slug, StringComparer.Ordinal))
        {
            if (!categoriesByPath.TryGetValue(group.Key, out Category? category))
                continue;

            // Stable order: first appearance across the category's products.
            List<string> labels = group
                .SelectMany(p => p.Specs)
                .Select(spec => spec.Label)
                .Where(label => !string.IsNullOrWhiteSpace(label) && attributesByLabel.ContainsKey(label))
                .Distinct(StringComparer.Ordinal)
                .ToList();

            for (int index = 0; index < labels.Count; index++)
            {
                string label = labels[index];
                bool numeric = NumericAttributeLabels.Contains(label);
                db.CategoryAttributeDefinitions.Add(new CategoryAttributeDefinition
                {
                    CategoryId = category.PublicId,
                    AttributeId = attributesByLabel[label].PublicId,
                    IsRequired = false,
                    IsFilterable = !NonFilterableLabels.Contains(label) && !numeric,
                    IsSortable = numeric,
                    IsComparable = !NonFilterableLabels.Contains(label),
                    SortOrder = index,
                });
            }
        }
    }

    /// <summary>
    /// One SupplierCategory per (supplier, category) the supplier lists products in.
    /// The category holding the most of the supplier's products is Primary; the
    /// rest are Secondary.
    /// </summary>
    private static void AddSupplierCategories(
        StockpileDbContext db,
        CatalogueDataset dataset,
        Dictionary<string, Supplier> supplierBySlug,
        Dictionary<string, Category> categoriesByPath)
    {
        foreach (IGrouping<string, ProductRow> bySupplier in dataset.Products
                     .GroupBy(p => p.SupplierSlug, StringComparer.Ordinal))
        {
            if (!supplierBySlug.TryGetValue(bySupplier.Key, out Supplier? supplier))
                continue;

            List<IGrouping<string, ProductRow>> categories = bySupplier
                .Where(p => p.CategoryPath.Count > 0)
                .GroupBy(p => p.CategoryPath[^1].Slug, StringComparer.Ordinal)
                .OrderByDescending(g => g.Count())
                .ThenBy(g => g.Key, StringComparer.Ordinal)
                .ToList();

            for (int index = 0; index < categories.Count; index++)
            {
                if (!categoriesByPath.TryGetValue(categories[index].Key, out Category? category))
                    continue;

                db.SupplierCategories.Add(new SupplierCategory
                {
                    SupplierId = supplier.PublicId,
                    CategoryId = category.PublicId,
                    SpecialtyLevel = index == 0 ? SpecialtyLevel.Primary : SpecialtyLevel.Secondary,
                    Quotable = true,
                });
            }
        }
    }

    /// <summary>
    /// Maps each supplier's declared district onto the reference geography. A
    /// district the platform does not know is skipped, never invented.
    /// </summary>
    private static async Task AddSupplierServiceAreasAsync(
        StockpileDbContext db,
        CatalogueDataset dataset,
        Dictionary<string, Supplier> supplierBySlug,
        CancellationToken ct)
    {
        HashSet<string> knownDistricts = (await db.Districts
                .Select(district => district.Code)
                .ToListAsync(ct))
            .ToHashSet(StringComparer.Ordinal);

        foreach (SupplierRow row in dataset.Suppliers)
        {
            if (string.IsNullOrWhiteSpace(row.District)
                || !supplierBySlug.TryGetValue(row.Slug, out Supplier? supplier))
            {
                continue;
            }

            string code = Slugify(row.District, 20);
            if (!knownDistricts.Contains(code))
                continue;

            db.SupplierServiceAreas.Add(new SupplierServiceArea
            {
                SupplierId = supplier.PublicId,
                DistrictCode = code,
                IsDefault = true,
            });
        }
    }

    private static string ResolveDatasetPath(IConfiguration configuration, string contentRootPath)
    {
        string? overridePath = configuration["CatalogueSeed:DatasetPath"];
        if (!string.IsNullOrWhiteSpace(overridePath))
            return Path.GetFullPath(overridePath, contentRootPath);

        // In development this finds the dataset at the repository root; in a
        // published deployment the project includes it under the content root.
        string[] searchRoots = [contentRootPath, AppContext.BaseDirectory];
        foreach (string searchRoot in searchRoots.Distinct(StringComparer.OrdinalIgnoreCase))
        {
            for (DirectoryInfo? dir = new(searchRoot); dir is not null; dir = dir.Parent)
            {
                string candidate = Path.Combine(dir.FullName, "tools", "catalogue-migrate", "out", "catalogue.json");
                if (File.Exists(candidate))
                    return candidate;
            }
        }

        throw new InvalidOperationException(
            "Catalogue seed dataset not found. Expected the published file "
            + "'tools/catalogue-migrate/out/catalogue.json' beside the API (or set "
            + "CatalogueSeed:DatasetPath to an absolute path). Ensure the catalogue seed data "
            + "is included in the deployment package.");
    }

    private static async Task<(CatalogueDataset Dataset, string Hash)> LoadDatasetAsync(
        string datasetPath, CancellationToken ct)
    {
        string json = await File.ReadAllTextAsync(datasetPath, ct);
        var dataset = JsonSerializer.Deserialize<CatalogueDataset>(json, JsonOptions)
            ?? throw new InvalidOperationException($"Catalogue dataset '{datasetPath}' is empty.");
        byte[] hash = SHA256.HashData(Encoding.UTF8.GetBytes(json));
        return (dataset, Convert.ToHexString(hash).ToLowerInvariant());
    }

    private static string OriginalsRoot(IConfiguration configuration, IWebHostEnvironment environment)
    {
        string? root = configuration["Storage:Root"];
        if (string.IsNullOrWhiteSpace(root))
            root = ".storage";
        return Path.Combine(
            environment.ContentRootPath,
            root.Replace('/', Path.DirectorySeparatorChar).Replace('\\', Path.DirectorySeparatorChar),
            "originals");
    }

    private static string? ParentOf(string path)
    {
        int slash = path.LastIndexOf('/');
        return slash > 0 ? path[..slash] : null;
    }

    private static string Slugify(string value, int maxLength)
    {
        var builder = new StringBuilder(value.Length);
        foreach (char c in value.Trim().ToLowerInvariant())
        {
            if (char.IsAsciiLetterOrDigit(c))
                builder.Append(c);
            else if (c is ' ' or '-' or '_' or '.' or '/' or '&' or '+')
                builder.Append('-');
        }

        string slug = builder.ToString();
        while (slug.Contains("--", StringComparison.Ordinal))
            slug = slug.Replace("--", "-", StringComparison.Ordinal);
        slug = slug.Trim('-');
        if (slug.Length == 0)
            slug = "item";
        return slug.Length <= maxLength ? slug : slug[..maxLength].TrimEnd('-');
    }

    private static string Truncate(string? value, int maxLength)
        => string.IsNullOrEmpty(value) ? string.Empty
            : value.Length <= maxLength ? value : value[..maxLength];

    private static IEnumerable<string> DistinctNames(IEnumerable<ProductRow> products, Func<ProductRow, string?> selector)
        => products
            .Select(selector)
            .Where(name => !string.IsNullOrWhiteSpace(name))
            .Select(name => name!.Trim())
            .Distinct(StringComparer.Ordinal)
            .OrderBy(name => name, StringComparer.Ordinal);

    private static string? ProductSpecValue(ProductRow product, string labelKey)
        => product.Specs
            .FirstOrDefault(spec => spec.Label.Equals(labelKey, StringComparison.OrdinalIgnoreCase))
            ?.Value
            ?.Trim();

    private static int? ParseLeadingInt(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;
        string trimmed = value.Trim();
        if (int.TryParse(trimmed, NumberStyles.Integer, CultureInfo.InvariantCulture, out int parsed))
            return parsed;
        return null;
    }

    /// <summary>Known origin names → ISO 3166-1 alpha-2. Unknown/ambiguous → null (honest).</summary>
    private static readonly Dictionary<string, string> CountryCodes = new(StringComparer.OrdinalIgnoreCase)
    {
        ["China"] = "CN",
        ["India"] = "IN",
        ["Sri Lanka"] = "LK",
        ["Japan"] = "JP",
        ["Brazil"] = "BR",
        ["Malaysia"] = "MY",
        ["Germany"] = "DE",
        ["Taiwan"] = "TW",
        ["U.S.A."] = "US",
        ["USA"] = "US",
        ["Italy"] = "IT",
        ["Saudi Arabia"] = "SA",
        ["South Korea"] = "KR",
        ["Pakistan"] = "PK",
        ["Canada"] = "CA",
        ["Thailand"] = "TH",
        ["Greece"] = "GR",
        ["South Africa"] = "ZA",
    };

    private static string? CountryCode(string? originName)
        => originName is not null
            && CountryCodes.TryGetValue(originName, out string? code)
            && code is not null
                ? code
                : null;

    private static StockState StockStateFrom(string? availability)
        => availability switch
        {
            "InStock" => StockState.InStock,
            "OutOfStock" => StockState.OutOfStock,
            "PreOrder" => StockState.MadeToOrder,
            "EnquireForAvailability" => StockState.EnquireForAvailability,
            _ => StockState.EnquireForAvailability,
        };

    private static PriceState PriceStateFrom(string? priceState)
        => priceState switch
        {
            "Public" => PriceState.Public,
            "OnRequest" => PriceState.OnRequest,
            "PriceOnRequest" => PriceState.OnRequest,
            "BulkTiered" => PriceState.BulkTiered,
            "Negotiable" => PriceState.Negotiable,
            _ => PriceState.OnRequest,
        };

    /// <summary>
    /// Maps a dataset unit label onto a platform unit. Both the short trade labels
    /// ("Kg", "Meters", "Nos.") and the long retail labels resolve to the same
    /// canonical code, so two spellings of one unit can never collide on the
    /// unique unit code.
    /// </summary>
    internal static UnitOfMeasure UnitFromLabel(string label)
        => label.Trim().ToLowerInvariant() switch
        {
            "nos." or "nos" or "pcs" or "piece" or "pieces" or "each"
                => Unit("each", "Each", "Each", DimensionKind.Count),
            "kg" or "kgs" or "kilograms (kg)" or "kilogram"
                => Unit("kg", "Kilogram", "Kilograms", DimensionKind.Mass),
            "meters" or "metres" or "meter" or "metre" or "meters (m)" or "m"
                => Unit("m", "Metre", "Metres", DimensionKind.Length),
            "sq. meters (m2)" or "sqm"
                => Unit("sqm", "Square Metre", "Square Metres", DimensionKind.Area),
            "yards" or "yard" or "yd" or "yds"
                => Unit("yd", "Yard", "Yards", DimensionKind.Length),
            "set" or "sets"
                => Unit("set", "Set", "Sets", DimensionKind.Count),
            "dozen" or "dz" or "doz"
                => Unit("dozen", "Dozen", "Dozens", DimensionKind.Count),
            "gross"
                => Unit("gross", "Gross", "Gross", DimensionKind.Count),
            "cone" or "cones"
                => Unit("cone", "Cone", "Cones", DimensionKind.Count),
            "pack" or "packs"
                => Unit("pack", "Pack", "Packs", DimensionKind.Count),
            "lot" or "lots"
                => Unit("lot", "Lot", "Lots", DimensionKind.Count),
            "style" or "styles"
                => Unit("style", "Style", "Styles", DimensionKind.Count),
            "project" or "projects"
                => Unit("project", "Project", "Projects", DimensionKind.Count),
            "hour" or "hours" or "hr"
                => Unit("hour", "Hour", "Hours", DimensionKind.Time),
            "day" or "days"
                => Unit("day", "Day", "Days", DimensionKind.Time),
            "month" or "months"
                => Unit("month", "Month", "Months", DimensionKind.Time),
            _ => Unit(Slugify(label, 80), label.Trim(), label.Trim(), DimensionKind.Count),
        };

    /// <summary>Standard apparel trade units that RFQs can always choose from.</summary>
    internal static IEnumerable<UnitOfMeasure> StandardApparelUnits()
    {
        yield return Unit("each", "Each", "Each", DimensionKind.Count);
        yield return Unit("kg", "Kilogram", "Kilograms", DimensionKind.Mass);
        yield return Unit("m", "Metre", "Metres", DimensionKind.Length);
        yield return Unit("yd", "Yard", "Yards", DimensionKind.Length);
        yield return Unit("sqm", "Square Metre", "Square Metres", DimensionKind.Area);
        yield return Unit("roll", "Roll", "Rolls", DimensionKind.Count);
        yield return Unit("dozen", "Dozen", "Dozens", DimensionKind.Count);
        yield return Unit("gross", "Gross", "Gross", DimensionKind.Count);
        yield return Unit("set", "Set", "Sets", DimensionKind.Count);
        yield return Unit("pack", "Pack", "Packs", DimensionKind.Count);
        yield return Unit("cone", "Cone", "Cones", DimensionKind.Count);
        yield return Unit("lot", "Lot", "Lots", DimensionKind.Count);
        yield return Unit("style", "Style", "Styles", DimensionKind.Count);
        yield return Unit("project", "Project", "Projects", DimensionKind.Count);
        yield return Unit("hour", "Hour", "Hours", DimensionKind.Time);
        yield return Unit("day", "Day", "Days", DimensionKind.Time);
        yield return Unit("month", "Month", "Months", DimensionKind.Time);
    }

    private static UnitOfMeasure Unit(string code, string name, string pluralName, DimensionKind dimension)
        => new() { Code = code, Name = name, PluralName = pluralName, DimensionKind = dimension };

    // ------------------------------------------------------- dataset DTOs

    internal sealed record CatalogueDataset(
        List<CategoryRow> Categories,
        List<ProductRow> Products,
        List<SupplierRow> Suppliers);

    internal sealed record CategoryRow(
        string Slug, string Path, string Name, string? NameSi, string? Description, int? ProductCount, string? ImageFile);

    internal sealed record ProductRow(
        string Slug, string Url, string Sku, string Name, string? Brand, string? Manufacturer,
        List<CategoryRefRow> CategoryPath, string SupplierSlug, string SupplierName,
        string? Price, string Currency, string Availability, string? PriceState,
        string? Description, List<SpecRow> Specs, int? LeadTimeDays, string? Unit,
        string? Material, string? Warranty, List<ImageRow>? Images);

    internal sealed record CategoryRefRow(string Name, string Slug);

    internal sealed record SpecRow(string Label, string Value);

    internal sealed record ImageRow(string Url, string? File, bool IsPrimary);

    internal sealed record SupplierRow(
        string Slug, string DisplayName, string Url, bool Verified, string? About,
        string? Website, string? Phone, string? Email, string? Location,
        LatLngRow? LatLng, int? ProductsCount, string? LogoFile, string? District = null);

    internal sealed record LatLngRow(double Lat, double Lng);

    internal sealed record MediaManifestEntry(
        string SourceUrl, string FileRelative, string Sha256, string ContentType,
        long ByteSize, DateTime FetchedAt, string Licence, string ProvenanceAuthorisation);

    /// <summary>Outcome of <see cref="EnsureMediaBytesAsync"/>: bytes restored, and manifest entries whose source bytes the dataset no longer holds.</summary>
    internal readonly record struct MediaRestoreReport(int Copied, int MissingSources);
}