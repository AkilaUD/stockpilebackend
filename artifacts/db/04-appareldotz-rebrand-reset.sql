-- ============================================================================
--  ApparelDotz rebrand — catalogue + content + plan reset
--  ---------------------------------------------------------------------------
--  Clears construction harvest data so the next API boot can re-seed from:
--    tools/catalogue-migrate/out/catalogue.json   (apparel sample)
--    tools/catalogue-migrate/out/media-manifest.json  ([])
--    tools/content-migrate/out/articles.json
--    DbSeeder ReferencePlans (Starter / Standard / Enterprise apparel features)
--
--  Does NOT drop the database, users, or org membership. For a full LocalDB
--  wipe use tools/appareldotz-rebrand/reset-and-reseed.ps1 instead.
--
--  LocalDB:
--    sqlcmd -S "(localdb)\MSSQLLocalDB" -d Stockpile_Dev -E -f 65001 -i artifacts/db/04-appareldotz-rebrand-reset.sql
--  Then restart the API with Database:AutoMigrate=true (or run the PS1 helper).
-- ============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

/* ---- Procurement / orders that may reference catalogue rows -------------- */
IF OBJECT_ID(N'dbo.NegotiationMessages', N'U') IS NOT NULL DELETE FROM dbo.NegotiationMessages;
IF OBJECT_ID(N'dbo.PurchaseOrderStatusHistories', N'U') IS NOT NULL DELETE FROM dbo.PurchaseOrderStatusHistories;
IF OBJECT_ID(N'dbo.PurchaseOrderItems', N'U') IS NOT NULL DELETE FROM dbo.PurchaseOrderItems;
IF OBJECT_ID(N'dbo.PurchaseOrders', N'U') IS NOT NULL DELETE FROM dbo.PurchaseOrders;
IF OBJECT_ID(N'dbo.QuoteRevisionItems', N'U') IS NOT NULL DELETE FROM dbo.QuoteRevisionItems;
IF OBJECT_ID(N'dbo.QuoteRevisions', N'U') IS NOT NULL DELETE FROM dbo.QuoteRevisions;
IF OBJECT_ID(N'dbo.Quotes', N'U') IS NOT NULL DELETE FROM dbo.Quotes;
IF OBJECT_ID(N'dbo.RFQMatches', N'U') IS NOT NULL DELETE FROM dbo.RFQMatches;
IF OBJECT_ID(N'dbo.RFQItems', N'U') IS NOT NULL DELETE FROM dbo.RFQItems;
IF OBJECT_ID(N'dbo.RFQStatusHistory', N'U') IS NOT NULL DELETE FROM dbo.RFQStatusHistory;
IF OBJECT_ID(N'dbo.RFQs', N'U') IS NOT NULL DELETE FROM dbo.RFQs;

/* ---- Subscriptions (so apparel plan entitlements can re-insert) ---------- */
IF OBJECT_ID(N'dbo.SubscriptionPayments', N'U') IS NOT NULL DELETE FROM dbo.SubscriptionPayments;
IF OBJECT_ID(N'dbo.SubscriptionInvoices', N'U') IS NOT NULL DELETE FROM dbo.SubscriptionInvoices;
IF OBJECT_ID(N'dbo.SupplierSubscriptions', N'U') IS NOT NULL DELETE FROM dbo.SupplierSubscriptions;
IF OBJECT_ID(N'dbo.SubscriptionEntitlements', N'U') IS NOT NULL DELETE FROM dbo.SubscriptionEntitlements;
IF OBJECT_ID(N'dbo.SubscriptionPlans', N'U') IS NOT NULL DELETE FROM dbo.SubscriptionPlans;

/* ---- Catalogue tree ------------------------------------------------------ */
IF OBJECT_ID(N'dbo.ProductMedia', N'U') IS NOT NULL DELETE FROM dbo.ProductMedia;
IF OBJECT_ID(N'dbo.ProductAttributeValues', N'U') IS NOT NULL DELETE FROM dbo.ProductAttributeValues;
IF OBJECT_ID(N'dbo.ProductPriceHistory', N'U') IS NOT NULL DELETE FROM dbo.ProductPriceHistory;
IF OBJECT_ID(N'dbo.ProductPrices', N'U') IS NOT NULL DELETE FROM dbo.ProductPrices;
IF OBJECT_ID(N'dbo.StockAdjustments', N'U') IS NOT NULL DELETE FROM dbo.StockAdjustments;
IF OBJECT_ID(N'dbo.ProductStocks', N'U') IS NOT NULL DELETE FROM dbo.ProductStocks;
IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DELETE FROM dbo.Products;

IF OBJECT_ID(N'dbo.SupplierBadges', N'U') IS NOT NULL DELETE FROM dbo.SupplierBadges;
IF OBJECT_ID(N'dbo.SupplierVerifications', N'U') IS NOT NULL DELETE FROM dbo.SupplierVerifications;
IF OBJECT_ID(N'dbo.SupplierServiceAreas', N'U') IS NOT NULL DELETE FROM dbo.SupplierServiceAreas;
IF OBJECT_ID(N'dbo.SupplierAudiencePolicies', N'U') IS NOT NULL DELETE FROM dbo.SupplierAudiencePolicies;
IF OBJECT_ID(N'dbo.SupplierCategories', N'U') IS NOT NULL DELETE FROM dbo.SupplierCategories;
IF OBJECT_ID(N'dbo.SupplierPublicPageConfigs', N'U') IS NOT NULL DELETE FROM dbo.SupplierPublicPageConfigs;
IF OBJECT_ID(N'dbo.SupplierProfiles', N'U') IS NOT NULL DELETE FROM dbo.SupplierProfiles;
IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NOT NULL DELETE FROM dbo.Suppliers;

IF OBJECT_ID(N'dbo.CategoryAttributeDefinitions', N'U') IS NOT NULL DELETE FROM dbo.CategoryAttributeDefinitions;
IF OBJECT_ID(N'dbo.RegistrationDraftCategories', N'U') IS NOT NULL DELETE FROM dbo.RegistrationDraftCategories;
IF OBJECT_ID(N'dbo.Categories', N'U') IS NOT NULL DELETE FROM dbo.Categories;

IF OBJECT_ID(N'dbo.AttributeOptions', N'U') IS NOT NULL DELETE FROM dbo.AttributeOptions;
IF OBJECT_ID(N'dbo.AttributeDefinitions', N'U') IS NOT NULL DELETE FROM dbo.AttributeDefinitions;
IF OBJECT_ID(N'dbo.Brands', N'U') IS NOT NULL DELETE FROM dbo.Brands;
IF OBJECT_ID(N'dbo.Manufacturers', N'U') IS NOT NULL DELETE FROM dbo.Manufacturers;
/* Units and harvested media belong to the old construction/Stockpile data. The
   seeder re-creates the apparel units; MediaAssets rows harvested from the old
   storefront are orphaned once products/suppliers/content are gone. Every table
   that references them was cleared above, so these deletes cannot violate an FK. */
IF OBJECT_ID(N'dbo.UnitOfMeasures', N'U') IS NOT NULL DELETE FROM dbo.UnitOfMeasures;
IF OBJECT_ID(N'dbo.SupplierPublicPageConfigs', N'U') IS NOT NULL DELETE FROM dbo.SupplierPublicPageConfigs;
IF OBJECT_ID(N'dbo.MediaAssets', N'U') IS NOT NULL
    DELETE FROM dbo.MediaAssets WHERE ProvenanceSourceUrl LIKE N'https://stockpile.lk/%';

/* ---- Editorial content --------------------------------------------------- */
IF OBJECT_ID(N'dbo.ContentItemTags', N'U') IS NOT NULL DELETE FROM dbo.ContentItemTags;
IF OBJECT_ID(N'dbo.ContentItemCategories', N'U') IS NOT NULL DELETE FROM dbo.ContentItemCategories;
IF OBJECT_ID(N'dbo.ContentItems', N'U') IS NOT NULL DELETE FROM dbo.ContentItems;
IF OBJECT_ID(N'dbo.ContentCategories', N'U') IS NOT NULL DELETE FROM dbo.ContentCategories;
IF OBJECT_ID(N'dbo.ContentTags', N'U') IS NOT NULL DELETE FROM dbo.ContentTags;

/* ---- Seed markers (force re-seed on next boot) --------------------------- */
IF OBJECT_ID(N'dbo.SystemSettings', N'U') IS NOT NULL
BEGIN
    DELETE FROM dbo.SystemSettings
    WHERE [Key] IN (
        N'catalogue.seeded.v3',
        N'content.seeded.v1',
        N'content.seeded.v2'
    );
END;

COMMIT TRANSACTION;

SELECT
    (SELECT COUNT(*) FROM dbo.Products) AS Products,
    (SELECT COUNT(*) FROM dbo.Suppliers) AS Suppliers,
    (SELECT COUNT(*) FROM dbo.Categories) AS Categories,
    (SELECT COUNT(*) FROM dbo.ContentItems) AS ContentItems,
    (SELECT COUNT(*) FROM dbo.SubscriptionPlans) AS SubscriptionPlans,
    (SELECT COUNT(*) FROM dbo.UnitOfMeasures) AS UnitOfMeasures,
    (SELECT COUNT(*) FROM dbo.MediaAssets) AS MediaAssets,
    (SELECT COUNT(*) FROM dbo.SystemSettings WHERE [Key] LIKE N'%.seeded.%') AS SeedMarkers;
GO
