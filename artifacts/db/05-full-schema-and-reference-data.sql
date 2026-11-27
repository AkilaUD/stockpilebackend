-- ============================================================================
--  Full schema + reference data script
--  Source database : db72840 (read-only snapshot)
--  Generated (UTC) : 2026-11-27 13:44:52
--  Idempotent: every object is created only if it does not exist.
--  Reference data tables: __EFMigrationsHistory, Countries, Provinces, Districts, Permissions, Roles, RolePermissions, UnitOfMeasures, StateTransitions
--  User, session, audit, media and catalogue rows are intentionally NOT included;
--  catalogue/content are loaded by CatalogueSeeder / ContentSeeder on API boot.
-- ============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

-- ---------------------------------------------------------------- TABLES
IF OBJECT_ID(N'[dbo].[__EFMigrationsHistory]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY CLUSTERED ([MigrationId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Addresses]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Addresses] (
        [Id] uniqueidentifier NOT NULL,
        [Line1] nvarchar(200) NOT NULL,
        [Line2] nvarchar(200) NULL,
        [City] nvarchar(100) NOT NULL,
        [District] nvarchar(20) NOT NULL,
        [Province] nvarchar(20) NOT NULL,
        [PostalCode] nvarchar(20) NULL,
        [CountryCode] nvarchar(2) NOT NULL,
        [Latitude] decimal(9,6) NULL,
        [Longitude] decimal(9,6) NULL,
        [IsDefaultBilling] bit NOT NULL,
        [IsDefaultDelivery] bit NOT NULL,
        [OrganizationId] uniqueidentifier NULL,
        [UserId] uniqueidentifier NULL,
        CONSTRAINT [PK_Addresses] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_Addresses_Latitude] CHECK ([Latitude] IS NULL OR [Latitude]>=(-90) AND [Latitude]<=(90)),
        CONSTRAINT [CK_Addresses_Longitude] CHECK ([Longitude] IS NULL OR [Longitude]>=(-180) AND [Longitude]<=(180)),
        CONSTRAINT [CK_Addresses_Owner] CHECK ([OrganizationId] IS NOT NULL AND [UserId] IS NULL OR [OrganizationId] IS NULL AND [UserId] IS NOT NULL)
    );
END
GO

IF OBJECT_ID(N'[dbo].[AttributeDefinitions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[AttributeDefinitions] (
        [PublicId] uniqueidentifier NOT NULL,
        [Code] nvarchar(80) NOT NULL,
        [DisplayName] nvarchar(120) NOT NULL,
        [DataType] nvarchar(40) NOT NULL,
        [UnitOfMeasureId] uniqueidentifier NULL,
        [IsSystem] bit NOT NULL,
        [HelpText] nvarchar(500) NULL,
        [DisplayFormat] nvarchar(40) NULL,
        [Searchable] bit NOT NULL,
        CONSTRAINT [PK_AttributeDefinitions] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[AttributeOptions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[AttributeOptions] (
        [PublicId] uniqueidentifier NOT NULL,
        [AttributeId] uniqueidentifier NOT NULL,
        [Code] nvarchar(80) NOT NULL,
        [DisplayName] nvarchar(120) NOT NULL,
        [SortOrder] int NOT NULL,
        [Swatch] nvarchar(9) NULL,
        CONSTRAINT [PK_AttributeOptions] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[AuditLogs]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[AuditLogs] (
        [Id] bigint IDENTITY(1,1) NOT NULL,
        [ActorId] uniqueidentifier NULL,
        [ActorOrganizationId] uniqueidentifier NULL,
        [Action] nvarchar(100) NOT NULL,
        [TargetType] nvarchar(100) NOT NULL,
        [TargetId] nvarchar(100) NULL,
        [Result] nvarchar(40) NOT NULL,
        [IpAddress] nvarchar(45) NULL,
        [UserAgent] nvarchar(400) NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        [CorrelationId] nvarchar(64) NULL,
        [Metadata] nvarchar(max) NULL,
        CONSTRAINT [PK_AuditLogs] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_AuditLogs_Result] CHECK ([Result]='Denied' OR [Result]='Failure' OR [Result]='Success')
    );
END
GO

IF OBJECT_ID(N'[dbo].[Brands]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Brands] (
        [PublicId] uniqueidentifier NOT NULL,
        [Code] nvarchar(80) NOT NULL,
        [Name] nvarchar(160) NOT NULL,
        [Website] nvarchar(300) NULL,
        [LogoMediaId] uniqueidentifier NULL,
        [CountryCode] nvarchar(2) NULL,
        CONSTRAINT [PK_Brands] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Categories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Categories] (
        [PublicId] uniqueidentifier NOT NULL,
        [ParentId] uniqueidentifier NULL,
        [Slug] nvarchar(160) NOT NULL,
        [Name] nvarchar(160) NOT NULL,
        [NameSi] nvarchar(160) NULL,
        [Description] nvarchar(2000) NULL,
        [ImageMediaId] uniqueidentifier NULL,
        [IconKey] nvarchar(40) NULL,
        [SortOrder] int NOT NULL,
        [IsActive] bit NOT NULL,
        [ProcurementMetaphor] nvarchar(max) NULL,
        [MaterializedPath] nvarchar(400) NOT NULL,
        CONSTRAINT [PK_Categories] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[CategoryAttributeDefinitions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[CategoryAttributeDefinitions] (
        [CategoryId] uniqueidentifier NOT NULL,
        [AttributeId] uniqueidentifier NOT NULL,
        [IsRequired] bit NOT NULL,
        [IsFilterable] bit NOT NULL,
        [IsSortable] bit NOT NULL,
        [IsComparable] bit NOT NULL,
        [SortOrder] int NOT NULL,
        [DefaultValue] nvarchar(200) NULL,
        [AppliesToItemType] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_CategoryAttributeDefinitions] PRIMARY KEY CLUSTERED ([CategoryId], [AttributeId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ContentCategories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ContentCategories] (
        [PublicId] uniqueidentifier NOT NULL,
        [Slug] nvarchar(160) NOT NULL,
        [Name] nvarchar(160) NOT NULL,
        [NameSi] nvarchar(160) NULL,
        [Description] nvarchar(1000) NULL,
        [SortOrder] int NOT NULL,
        [IsActive] bit NOT NULL,
        CONSTRAINT [PK_ContentCategories] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ContentItemCategories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ContentItemCategories] (
        [ContentId] uniqueidentifier NOT NULL,
        [CategoryId] uniqueidentifier NOT NULL,
        CONSTRAINT [PK_ContentItemCategories] PRIMARY KEY CLUSTERED ([ContentId], [CategoryId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ContentItems]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ContentItems] (
        [PublicId] uniqueidentifier NOT NULL,
        [Kind] nvarchar(40) NOT NULL,
        [Title] nvarchar(300) NOT NULL,
        [Slug] nvarchar(200) NOT NULL,
        [Excerpt] nvarchar(1000) NULL,
        [Body] nvarchar(max) NOT NULL,
        [HeroImageMediaId] uniqueidentifier NULL,
        [AuthorUserId] uniqueidentifier NULL,
        [EditorUserId] uniqueidentifier NULL,
        [Status] nvarchar(40) NOT NULL,
        [PublishedAt] datetime2(7) NULL,
        [ScheduledAt] datetime2(7) NULL,
        [MetaTitle] nvarchar(200) NULL,
        [MetaDescription] nvarchar(400) NULL,
        [CanonicalUrl] nvarchar(400) NULL,
        [Locale] nvarchar(5) NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_ContentItems] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_ContentItems_Kind] CHECK ([Kind]='TechnicalArticle' OR [Kind]='SupplierSpotlight' OR [Kind]='ProcurementEducation' OR [Kind]='MaterialGuide' OR [Kind]='CategoryGuide' OR [Kind]='SupplierStory' OR [Kind]='ProjectCaseStudy' OR [Kind]='NewsArticle'),
        CONSTRAINT [CK_ContentItems_Status] CHECK ([Status]='Archived' OR [Status]='Published' OR [Status]='Scheduled' OR [Status]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[ContentItemTags]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ContentItemTags] (
        [ContentId] uniqueidentifier NOT NULL,
        [TagId] uniqueidentifier NOT NULL,
        CONSTRAINT [PK_ContentItemTags] PRIMARY KEY CLUSTERED ([ContentId], [TagId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ContentTags]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ContentTags] (
        [PublicId] uniqueidentifier NOT NULL,
        [Slug] nvarchar(160) NOT NULL,
        [Name] nvarchar(160) NOT NULL,
        CONSTRAINT [PK_ContentTags] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Countries]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Countries] (
        [Code] nvarchar(2) NOT NULL,
        [Name] nvarchar(100) NOT NULL,
        [NumericCode] nvarchar(3) NOT NULL,
        CONSTRAINT [PK_Countries] PRIMARY KEY CLUSTERED ([Code])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Districts]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Districts] (
        [Code] nvarchar(20) NOT NULL,
        [Name] nvarchar(60) NOT NULL,
        [ProvinceCode] nvarchar(20) NOT NULL,
        CONSTRAINT [PK_Districts] PRIMARY KEY CLUSTERED ([Code])
    );
END
GO

IF OBJECT_ID(N'[dbo].[EmailVerificationTokens]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[EmailVerificationTokens] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [TokenHash] nvarchar(64) NOT NULL,
        [CreatedAtUtc] datetime2(7) NOT NULL,
        [ExpiresAtUtc] datetime2(7) NOT NULL,
        [UsedAtUtc] datetime2(7) NULL,
        CONSTRAINT [PK_EmailVerificationTokens] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[FeatureFlags]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[FeatureFlags] (
        [Code] nvarchar(80) NOT NULL,
        [Enabled] bit NOT NULL,
        [RolloutPercent] int NOT NULL,
        [AllowedEnvironments] nvarchar(200) NOT NULL,
        CONSTRAINT [PK_FeatureFlags] PRIMARY KEY CLUSTERED ([Code]),
        CONSTRAINT [CK_FeatureFlags_RolloutPercent] CHECK ([RolloutPercent]>=(0) AND [RolloutPercent]<=(100))
    );
END
GO

IF OBJECT_ID(N'[dbo].[IdempotencyKeys]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[IdempotencyKeys] (
        [OwnerId] uniqueidentifier NOT NULL,
        [Key] nvarchar(100) NOT NULL,
        [RequestHash] nvarchar(64) NOT NULL,
        [ResponseReference] nvarchar(400) NULL,
        [ResponseStatus] int NULL,
        [ExpiresAt] datetime2(7) NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_IdempotencyKeys] PRIMARY KEY CLUSTERED ([OwnerId], [Key])
    );
END
GO

IF OBJECT_ID(N'[dbo].[LoginSessions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[LoginSessions] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [IssuedAt] datetime2(7) NOT NULL,
        [ExpiresAt] datetime2(7) NOT NULL,
        [RevokedAt] datetime2(7) NULL,
        [IpAddress] nvarchar(45) NULL,
        [UserAgent] nvarchar(400) NULL,
        [LastSeenAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_LoginSessions] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Manufacturers]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Manufacturers] (
        [PublicId] uniqueidentifier NOT NULL,
        [Code] nvarchar(80) NOT NULL,
        [Name] nvarchar(160) NOT NULL,
        [Website] nvarchar(300) NULL,
        [CountryCode] nvarchar(2) NULL,
        CONSTRAINT [PK_Manufacturers] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[MediaAssets]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[MediaAssets] (
        [PublicId] uniqueidentifier NOT NULL,
        [StorageKey] nvarchar(400) NOT NULL,
        [OriginalFileName] nvarchar(255) NOT NULL,
        [ContentType] nvarchar(120) NOT NULL,
        [ByteSize] bigint NOT NULL,
        [Sha256] nvarchar(64) NOT NULL,
        [Width] int NULL,
        [Height] int NULL,
        [FocalX] decimal(5,4) NULL,
        [FocalY] decimal(5,4) NULL,
        [AltText] nvarchar(160) NULL,
        [Caption] nvarchar(300) NULL,
        [ProvenanceSourceUrl] nvarchar(500) NULL,
        [ProvenanceRetrievedAt] datetime2(7) NULL,
        [ProvenanceAuthorisation] nvarchar(300) NULL,
        [ProvenanceLicense] nvarchar(120) NULL,
        [UploadedBy] uniqueidentifier NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_MediaAssets] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_MediaAssets_ByteSize] CHECK ([ByteSize]>=(0)),
        CONSTRAINT [CK_MediaAssets_FocalX] CHECK ([FocalX] IS NULL OR [FocalX]>=(0) AND [FocalX]<=(1)),
        CONSTRAINT [CK_MediaAssets_FocalY] CHECK ([FocalY] IS NULL OR [FocalY]>=(0) AND [FocalY]<=(1)),
        CONSTRAINT [CK_MediaAssets_Height] CHECK ([Height] IS NULL OR [Height]>=(0)),
        CONSTRAINT [CK_MediaAssets_Status] CHECK ([Status]='Rejected' OR [Status]='Archived' OR [Status]='Active'),
        CONSTRAINT [CK_MediaAssets_Width] CHECK ([Width] IS NULL OR [Width]>=(0))
    );
END
GO

IF OBJECT_ID(N'[dbo].[NegotiationMessages]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[NegotiationMessages] (
        [PublicId] uniqueidentifier NOT NULL,
        [QuoteId] uniqueidentifier NOT NULL,
        [AgainstRevisionNumber] int NOT NULL,
        [Direction] nvarchar(40) NOT NULL,
        [Kind] nvarchar(40) NOT NULL,
        [Body] nvarchar(1000) NOT NULL,
        [CreatedBy] uniqueidentifier NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_NegotiationMessages] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_NegotiationMessages_Direction] CHECK ([Direction]='SupplierToBuyer' OR [Direction]='BuyerToSupplier'),
        CONSTRAINT [CK_NegotiationMessages_Kind] CHECK ([Kind]='General' OR [Kind]='DeliveryTermsRequest' OR [Kind]='AlternativeRequest' OR [Kind]='QuantityClarification' OR [Kind]='LeadTimeRequest' OR [Kind]='PriceRequest')
    );
END
GO

IF OBJECT_ID(N'[dbo].[NotificationPreferences]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[NotificationPreferences] (
        [UserId] uniqueidentifier NOT NULL,
        [Category] nvarchar(60) NOT NULL,
        [Channel] nvarchar(40) NOT NULL,
        [Enabled] bit NOT NULL CONSTRAINT [DF__Notificat__Enabl__7E37BEF6] DEFAULT (CONVERT([bit],(1))),
        CONSTRAINT [PK_NotificationPreferences] PRIMARY KEY CLUSTERED ([UserId], [Category], [Channel]),
        CONSTRAINT [CK_NotificationPreferences_Channel] CHECK ([Channel]='InApp' OR [Channel]='WhatsApp' OR [Channel]='Sms' OR [Channel]='Email')
    );
END
GO

IF OBJECT_ID(N'[dbo].[OrganizationMembers]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[OrganizationMembers] (
        [OrganizationId] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [RoleCode] nvarchar(80) NOT NULL,
        [InvitationStatus] nvarchar(40) NOT NULL,
        [JoinedAt] datetime2(7) NULL,
        CONSTRAINT [PK_OrganizationMembers] PRIMARY KEY CLUSTERED ([OrganizationId], [UserId], [RoleCode]),
        CONSTRAINT [CK_OrganizationMembers_InvitationStatus] CHECK ([InvitationStatus]='Revoked' OR [InvitationStatus]='Declined' OR [InvitationStatus]='Accepted' OR [InvitationStatus]='Pending')
    );
END
GO

IF OBJECT_ID(N'[dbo].[Organizations]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Organizations] (
        [PublicId] uniqueidentifier NOT NULL,
        [Name] nvarchar(200) NOT NULL,
        [Type] nvarchar(40) NOT NULL,
        [RegistrationNumber] nvarchar(60) NULL,
        [TaxId] nvarchar(60) NULL,
        [Website] nvarchar(300) NULL,
        [Status] nvarchar(40) NOT NULL,
        [PrimaryAddressId] uniqueidentifier NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_Organizations] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_Organizations_Status] CHECK ([Status]='Closed' OR [Status]='Suspended' OR [Status]='Active')
    );
END
GO

IF OBJECT_ID(N'[dbo].[OutboxMessages]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[OutboxMessages] (
        [Id] bigint IDENTITY(1,1) NOT NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        [EventType] nvarchar(100) NOT NULL,
        [Payload] nvarchar(max) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [Attempts] int NOT NULL,
        [NextAttemptAt] datetime2(7) NOT NULL,
        [CorrelationId] nvarchar(64) NULL,
        [DeadLetterReason] nvarchar(500) NULL,
        CONSTRAINT [PK_OutboxMessages] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_OutboxMessages_Status] CHECK ([Status]='DeadLettered' OR [Status]='Processed' OR [Status]='Pending')
    );
END
GO

IF OBJECT_ID(N'[dbo].[PasswordResetTokens]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PasswordResetTokens] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [TokenHash] nvarchar(64) NOT NULL,
        [CreatedAtUtc] datetime2(7) NOT NULL,
        [ExpiresAtUtc] datetime2(7) NOT NULL,
        [UsedAtUtc] datetime2(7) NULL,
        CONSTRAINT [PK_PasswordResetTokens] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Permissions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Permissions] (
        [Code] nvarchar(100) NOT NULL,
        [Description] nvarchar(200) NOT NULL,
        [Category] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_Permissions] PRIMARY KEY CLUSTERED ([Code])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ProductAttributeValues]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ProductAttributeValues] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [AttributeId] uniqueidentifier NOT NULL,
        [ValueText] nvarchar(600) NULL,
        [ValueNumber] decimal(18,4) NULL,
        [ValueBool] bit NULL,
        [OptionId] uniqueidentifier NULL,
        CONSTRAINT [PK_ProductAttributeValues] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ProductMedia]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ProductMedia] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [MediaAssetId] uniqueidentifier NOT NULL,
        [SortOrder] int NOT NULL,
        [IsPrimary] bit NOT NULL,
        [AltText] nvarchar(300) NULL,
        CONSTRAINT [PK_ProductMedia] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[ProductPriceHistory]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ProductPriceHistory] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [PreviousAmount] decimal(18,2) NOT NULL,
        [NewAmount] decimal(18,2) NOT NULL,
        [ChangedAt] datetime2(7) NOT NULL,
        [ChangedBy] uniqueidentifier NULL,
        [Reason] nvarchar(200) NULL,
        CONSTRAINT [PK_ProductPriceHistory] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_ProductPriceHistory_NonNegativeChange] CHECK ([PreviousAmount]>=(0) AND [NewAmount]>=(0))
    );
END
GO

IF OBJECT_ID(N'[dbo].[ProductPrices]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ProductPrices] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [Amount] decimal(18,2) NOT NULL,
        [PriceState] nvarchar(40) NOT NULL,
        [MinQty] decimal(18,2) NULL,
        [MaxQty] decimal(18,2) NULL,
        [EffectiveAt] datetime2(7) NOT NULL,
        [IsPublic] bit NOT NULL,
        CONSTRAINT [PK_ProductPrices] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_ProductPrices_PriceState] CHECK ([PriceState]='Negotiable' OR [PriceState]='BulkTiered' OR [PriceState]='OnRequest' OR [PriceState]='Public')
    );
END
GO

IF OBJECT_ID(N'[dbo].[Products]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Products] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [CategoryId] uniqueidentifier NOT NULL,
        [ItemType] nvarchar(40) NOT NULL,
        [Name] nvarchar(300) NOT NULL,
        [Slug] nvarchar(300) NOT NULL,
        [Sku] nvarchar(100) NOT NULL,
        [BrandId] uniqueidentifier NULL,
        [ManufacturerId] uniqueidentifier NULL,
        [Summary] nvarchar(500) NULL,
        [Description] nvarchar(max) NULL,
        [Status] nvarchar(40) NOT NULL,
        [CountryOfOriginCode] nvarchar(2) NULL,
        [MinOrderQuantity] decimal(18,2) NULL,
        [LeadTimeDays] int NULL,
        [TaxClassCode] nvarchar(40) NULL,
        [PublishedAt] datetime2(7) NULL,
        [SearchDocumentVersion] bigint NOT NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_Products] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_Products_Status] CHECK ([Status]='Archived' OR [Status]='Rejected' OR [Status]='Unpublished' OR [Status]='Published' OR [Status]='PendingReview' OR [Status]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[ProductStocks]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[ProductStocks] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [IsStockTracked] bit NOT NULL,
        [StockState] nvarchar(40) NOT NULL,
        [OnHand] int NOT NULL,
        [Reserved] int NOT NULL,
        [LowStockThreshold] int NULL,
        [LastMovementAt] datetime2(7) NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_ProductStocks] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_ProductStocks_NonNegative] CHECK ([OnHand]>=(0) AND [Reserved]>=(0)),
        CONSTRAINT [CK_ProductStocks_StockState] CHECK ([StockState]='EnquireForAvailability' OR [StockState]='MadeToOrder' OR [StockState]='OutOfStock' OR [StockState]='LowStock' OR [StockState]='InStock')
    );
END
GO

IF OBJECT_ID(N'[dbo].[Provinces]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Provinces] (
        [Code] nvarchar(20) NOT NULL,
        [Name] nvarchar(60) NOT NULL,
        CONSTRAINT [PK_Provinces] PRIMARY KEY CLUSTERED ([Code])
    );
END
GO

IF OBJECT_ID(N'[dbo].[PurchaseOrderItems]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PurchaseOrderItems] (
        [PublicId] uniqueidentifier NOT NULL,
        [PurchaseOrderId] uniqueidentifier NOT NULL,
        [LineNumber] int NOT NULL,
        [ProductId] uniqueidentifier NULL,
        [ProductNameSnapshot] nvarchar(500) NOT NULL,
        [SkuSnapshot] nvarchar(100) NULL,
        [Description] nvarchar(500) NOT NULL,
        [Quantity] decimal(18,4) NOT NULL,
        [UnitOfMeasureId] uniqueidentifier NOT NULL,
        [UnitPrice] decimal(18,4) NOT NULL,
        [LineDiscountPct] decimal(9,4) NULL,
        [LineTotal] decimal(18,4) NOT NULL,
        [StockState] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_PurchaseOrderItems] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_PurchaseOrderItems_StockState] CHECK ([StockState]='Consumed' OR [StockState]='Released' OR [StockState]='Held' OR [StockState]='NotRequired')
    );
END
GO

IF OBJECT_ID(N'[dbo].[PurchaseOrders]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PurchaseOrders] (
        [PublicId] uniqueidentifier NOT NULL,
        [OrderNumber] nvarchar(30) NOT NULL,
        [RfqId] uniqueidentifier NOT NULL,
        [QuoteId] uniqueidentifier NOT NULL,
        [QuoteRevisionId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [BuyerOrganizationId] uniqueidentifier NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [Subtotal] decimal(18,4) NOT NULL,
        [DiscountTotal] decimal(18,4) NOT NULL,
        [DeliveryCost] decimal(18,4) NOT NULL,
        [TaxAmount] decimal(18,4) NOT NULL,
        [GrandTotal] decimal(18,4) NOT NULL,
        [LeadTimeDays] int NULL,
        [PaymentTerms] nvarchar(300) NULL,
        [DeliveryTerms] nvarchar(300) NULL,
        [DeliveryLocationText] nvarchar(500) NULL,
        [RequestedDeliveryAt] datetime2(7) NULL,
        [StockReservation] nvarchar(40) NOT NULL,
        [ConfirmedAt] datetime2(7) NULL,
        [AcknowledgedAt] datetime2(7) NULL,
        [CancelledAt] datetime2(7) NULL,
        [CancelReason] nvarchar(400) NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_PurchaseOrders] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_PurchaseOrders_Status] CHECK ([Status]='Disputed' OR [Status]='Cancelled' OR [Status]='Fulfilled' OR [Status]='PartiallyFulfilled' OR [Status]='Processing' OR [Status]='SupplierAcknowledged' OR [Status]='Confirmed' OR [Status]='Draft'),
        CONSTRAINT [CK_PurchaseOrders_StockReservation] CHECK ([StockReservation]='Consumed' OR [StockReservation]='Released' OR [StockReservation]='Held' OR [StockReservation]='NotRequired')
    );
END
GO

IF OBJECT_ID(N'[dbo].[PurchaseOrderStatusHistories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PurchaseOrderStatusHistories] (
        [PublicId] uniqueidentifier NOT NULL,
        [PurchaseOrderId] uniqueidentifier NOT NULL,
        [FromState] nvarchar(40) NOT NULL,
        [ToState] nvarchar(40) NOT NULL,
        [ActorId] uniqueidentifier NULL,
        [Reason] nvarchar(400) NULL,
        [CorrelationId] nvarchar(64) NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_PurchaseOrderStatusHistories] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_PurchaseOrderStatusHistories_From] CHECK ([FromState]='Disputed' OR [FromState]='Cancelled' OR [FromState]='Fulfilled' OR [FromState]='PartiallyFulfilled' OR [FromState]='Processing' OR [FromState]='SupplierAcknowledged' OR [FromState]='Confirmed' OR [FromState]='Draft'),
        CONSTRAINT [CK_PurchaseOrderStatusHistories_To] CHECK ([ToState]='Disputed' OR [ToState]='Cancelled' OR [ToState]='Fulfilled' OR [ToState]='PartiallyFulfilled' OR [ToState]='Processing' OR [ToState]='SupplierAcknowledged' OR [ToState]='Confirmed' OR [ToState]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[QuoteRevisionItems]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[QuoteRevisionItems] (
        [PublicId] uniqueidentifier NOT NULL,
        [RevisionId] uniqueidentifier NOT NULL,
        [RfqItemId] uniqueidentifier NULL,
        [ProductId] uniqueidentifier NULL,
        [ProductNameSnapshot] nvarchar(500) NOT NULL,
        [SkuSnapshot] nvarchar(100) NULL,
        [Description] nvarchar(500) NOT NULL,
        [Quantity] decimal(18,4) NOT NULL,
        [UnitPrice] decimal(18,4) NOT NULL,
        [UnitOfMeasureId] uniqueidentifier NOT NULL,
        [LineDiscountPct] decimal(9,4) NULL,
        [LineTotal] decimal(18,4) NOT NULL,
        [SubstitutionNote] nvarchar(500) NULL,
        CONSTRAINT [PK_QuoteRevisionItems] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[QuoteRevisions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[QuoteRevisions] (
        [PublicId] uniqueidentifier NOT NULL,
        [QuoteId] uniqueidentifier NOT NULL,
        [RevisionNumber] int NOT NULL,
        [PreviousRevisionId] uniqueidentifier NULL,
        [CreatedBy] uniqueidentifier NOT NULL,
        [RevisionKind] nvarchar(40) NOT NULL,
        [RequestedChangeRef] uniqueidentifier NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [Subtotal] decimal(18,4) NOT NULL,
        [DiscountTotal] decimal(18,4) NOT NULL,
        [DeliveryCost] decimal(18,4) NOT NULL,
        [TaxAmount] decimal(18,4) NOT NULL,
        [GrandTotal] decimal(18,4) NOT NULL,
        [TaxState] nvarchar(40) NOT NULL,
        [LeadTimeDays] int NULL,
        [ValidUntil] datetime2(7) NULL,
        [PaymentTerms] nvarchar(300) NULL,
        [DeliveryTerms] nvarchar(300) NULL,
        [Inclusions] nvarchar(600) NULL,
        [Exclusions] nvarchar(600) NULL,
        [PackSizeNote] nvarchar(300) NULL,
        [MoqNote] nvarchar(300) NULL,
        [TechnicalNotes] nvarchar(2000) NULL,
        [SupplierNote] nvarchar(1000) NULL,
        [Status] nvarchar(40) NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_QuoteRevisions] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_QuoteRevisions_Kind] CHECK ([RevisionKind]='ResponseToRequest' OR [RevisionKind]='ScopeRevision' OR [RevisionKind]='LeadTimeRevision' OR [RevisionKind]='PriceRevision' OR [RevisionKind]='Initial'),
        CONSTRAINT [CK_QuoteRevisions_Status] CHECK ([Status]='Withdrawn' OR [Status]='Superseded' OR [Status]='Active'),
        CONSTRAINT [CK_QuoteRevisions_TaxState] CHECK ([TaxState]='TaxExempt' OR [TaxState]='TaxExcluded' OR [TaxState]='TaxIncluded')
    );
END
GO

IF OBJECT_ID(N'[dbo].[Quotes]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Quotes] (
        [PublicId] uniqueidentifier NOT NULL,
        [RfqId] uniqueidentifier NOT NULL,
        [RfqMatchId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [QuoteNumber] nvarchar(30) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [CurrentRevisionNumber] int NOT NULL,
        [ValidUntil] datetime2(7) NULL,
        [DeclinedAt] datetime2(7) NULL,
        [DeclineReason] nvarchar(400) NULL,
        [AcceptedAt] datetime2(7) NULL,
        [RejectedAt] datetime2(7) NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_Quotes] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_Quotes_Status] CHECK ([Status]='Expired' OR [Status]='Withdrawn' OR [Status]='Rejected' OR [Status]='Accepted' OR [Status]='Revised' OR [Status]='RevisionRequested' OR [Status]='UnderReview' OR [Status]='Submitted' OR [Status]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[RefreshSessions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RefreshSessions] (
        [Id] uniqueidentifier NOT NULL,
        [SessionId] uniqueidentifier NOT NULL,
        [TokenHash] nvarchar(64) NOT NULL,
        [ExpiresAt] datetime2(7) NOT NULL,
        [RotatedToId] uniqueidentifier NULL,
        [RevokedAt] datetime2(7) NULL,
        CONSTRAINT [PK_RefreshSessions] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[RegistrationDraftCategories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RegistrationDraftCategories] (
        [Id] uniqueidentifier NOT NULL,
        [DraftId] uniqueidentifier NOT NULL,
        [Slug] nvarchar(100) NOT NULL,
        CONSTRAINT [PK_RegistrationDraftCategories] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[RegistrationDrafts]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RegistrationDrafts] (
        [Id] uniqueidentifier NOT NULL,
        [TokenHash] nvarchar(64) NOT NULL,
        [Kind] nvarchar(16) NOT NULL,
        [Email] nvarchar(320) NULL,
        [FirstName] nvarchar(100) NULL,
        [LastName] nvarchar(100) NULL,
        [Phone] nvarchar(32) NULL,
        [CompanyName] nvarchar(200) NULL,
        [RegistrationNumber] nvarchar(64) NULL,
        [Website] nvarchar(300) NULL,
        [CreatedAtUtc] datetime2(7) NOT NULL,
        [UpdatedAtUtc] datetime2(7) NOT NULL,
        [ExpiresAtUtc] datetime2(7) NOT NULL,
        [CompletedAtUtc] datetime2(7) NULL,
        [UserId] uniqueidentifier NULL,
        CONSTRAINT [PK_RegistrationDrafts] PRIMARY KEY CLUSTERED ([Id])
    );
END
GO

IF OBJECT_ID(N'[dbo].[RFQItems]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RFQItems] (
        [PublicId] uniqueidentifier NOT NULL,
        [RfqId] uniqueidentifier NOT NULL,
        [LineNumber] int NOT NULL,
        [ProductId] uniqueidentifier NULL,
        [CategoryId] uniqueidentifier NULL,
        [Description] nvarchar(500) NOT NULL,
        [Specification] nvarchar(500) NULL,
        [Quantity] decimal(18,4) NOT NULL,
        [UnitOfMeasureId] uniqueidentifier NULL,
        [ExpectedAt] datetime2(7) NULL,
        [Notes] nvarchar(500) NULL,
        CONSTRAINT [PK_RFQItems] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[RFQMatches]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RFQMatches] (
        [PublicId] uniqueidentifier NOT NULL,
        [RfqId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [MatchScore] decimal(9,4) NOT NULL,
        [MatchReasons] nvarchar(400) NOT NULL,
        [NotifiedAt] datetime2(7) NULL,
        [ViewedAt] datetime2(7) NULL,
        [RespondedAt] datetime2(7) NULL,
        [DeclineReason] nvarchar(400) NULL,
        [ExpiryAt] datetime2(7) NULL,
        CONSTRAINT [PK_RFQMatches] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_RFQMatches_Status] CHECK ([Status]='Blocked' OR [Status]='Expired' OR [Status]='Declined' OR [Status]='Quoting' OR [Status]='Viewed' OR [Status]='Notified' OR [Status]='Matched')
    );
END
GO

IF OBJECT_ID(N'[dbo].[RFQs]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RFQs] (
        [PublicId] uniqueidentifier NOT NULL,
        [OrganizationId] uniqueidentifier NOT NULL,
        [ProjectId] uniqueidentifier NULL,
        [ReferenceCode] nvarchar(30) NOT NULL,
        [Title] nvarchar(300) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [DeliveryAddressId] uniqueidentifier NULL,
        [DeliveryLocationText] nvarchar(300) NULL,
        [RequestedDeliveryAt] datetime2(7) NULL,
        [BudgetAmount] decimal(18,4) NULL,
        [CurrencyCode] nvarchar(3) NULL,
        [SubstitutionsAllowed] bit NOT NULL,
        [ProductionNotes] nvarchar(500) NULL,
        [SpecialInstructions] nvarchar(2000) NULL,
        [Visibility] nvarchar(40) NOT NULL,
        [Source] nvarchar(40) NOT NULL,
        [ExpiryAt] datetime2(7) NULL,
        [SubmittedAt] datetime2(7) NULL,
        [CancelledAt] datetime2(7) NULL,
        [CancelReason] nvarchar(400) NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_RFQs] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_RFQs_Source] CHECK ([Source]='ProcurementList' OR [Source]='DocumentImport' OR [Source]='ProductSelection' OR [Source]='Manual'),
        CONSTRAINT [CK_RFQs_Status] CHECK ([Status]='Expired' OR [Status]='Closed' OR [Status]='Cancelled' OR [Status]='Ordered' OR [Status]='PartiallyAwarded' OR [Status]='Awarded' OR [Status]='Negotiating' OR [Status]='ReceivingQuotes' OR [Status]='Dispatched' OR [Status]='Matching' OR [Status]='Submitted' OR [Status]='Draft'),
        CONSTRAINT [CK_RFQs_Visibility] CHECK ([Visibility]='MatchedOnly' OR [Visibility]='Public')
    );
END
GO

IF OBJECT_ID(N'[dbo].[RFQStatusHistory]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RFQStatusHistory] (
        [PublicId] uniqueidentifier NOT NULL,
        [RfqId] uniqueidentifier NOT NULL,
        [FromState] nvarchar(40) NOT NULL,
        [ToState] nvarchar(40) NOT NULL,
        [ActorId] uniqueidentifier NULL,
        [Reason] nvarchar(400) NULL,
        [CorrelationId] nvarchar(100) NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_RFQStatusHistory] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_RFQStatusHistory_FromState] CHECK ([FromState]='Expired' OR [FromState]='Closed' OR [FromState]='Cancelled' OR [FromState]='Ordered' OR [FromState]='PartiallyAwarded' OR [FromState]='Awarded' OR [FromState]='Negotiating' OR [FromState]='ReceivingQuotes' OR [FromState]='Dispatched' OR [FromState]='Matching' OR [FromState]='Submitted' OR [FromState]='Draft'),
        CONSTRAINT [CK_RFQStatusHistory_ToState] CHECK ([ToState]='Expired' OR [ToState]='Closed' OR [ToState]='Cancelled' OR [ToState]='Ordered' OR [ToState]='PartiallyAwarded' OR [ToState]='Awarded' OR [ToState]='Negotiating' OR [ToState]='ReceivingQuotes' OR [ToState]='Dispatched' OR [ToState]='Matching' OR [ToState]='Submitted' OR [ToState]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[RolePermissions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[RolePermissions] (
        [RoleCode] nvarchar(80) NOT NULL,
        [PermissionCode] nvarchar(100) NOT NULL,
        CONSTRAINT [PK_RolePermissions] PRIMARY KEY CLUSTERED ([RoleCode], [PermissionCode])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Roles]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Roles] (
        [Code] nvarchar(80) NOT NULL,
        [Name] nvarchar(100) NOT NULL,
        [Scope] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_Roles] PRIMARY KEY CLUSTERED ([Code]),
        CONSTRAINT [CK_Roles_Scope] CHECK ([Scope]='Supplier' OR [Scope]='Organization' OR [Scope]='Platform')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SecurityEvents]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SecurityEvents] (
        [Id] bigint IDENTITY(1,1) NOT NULL,
        [Type] nvarchar(40) NOT NULL,
        [ActorId] uniqueidentifier NULL,
        [UserId] uniqueidentifier NULL,
        [IpAddress] nvarchar(45) NULL,
        [UserAgent] nvarchar(400) NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        [CorrelationId] nvarchar(64) NULL,
        [Detail] nvarchar(500) NULL,
        [Metadata] nvarchar(max) NULL,
        CONSTRAINT [PK_SecurityEvents] PRIMARY KEY CLUSTERED ([Id]),
        CONSTRAINT [CK_SecurityEvents_Type] CHECK ([Type]='RefreshReuseDetected' OR [Type]='WebhookSignatureFailure' OR [Type]='RateLimitHit' OR [Type]='PrivilegeChanged' OR [Type]='AllSessionsRevoked' OR [Type]='SessionRevoked' OR [Type]='EmailVerified' OR [Type]='EmailVerificationRequested' OR [Type]='PasswordResetCompleted' OR [Type]='PasswordResetRequested' OR [Type]='PasswordChanged' OR [Type]='LockoutReleased' OR [Type]='LockoutTriggered' OR [Type]='LoginFailure' OR [Type]='LoginSuccess')
    );
END
GO

IF OBJECT_ID(N'[dbo].[StateTransitions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[StateTransitions] (
        [Entity] nvarchar(40) NOT NULL,
        [FromState] nvarchar(40) NOT NULL,
        [ToState] nvarchar(40) NOT NULL,
        [PermissionCode] nvarchar(100) NULL,
        [RequiresReason] bit NOT NULL,
        [IsForbidden] bit NOT NULL,
        [Notes] nvarchar(300) NULL,
        CONSTRAINT [PK_StateTransitions] PRIMARY KEY CLUSTERED ([Entity], [FromState], [ToState])
    );
END
GO

IF OBJECT_ID(N'[dbo].[StockAdjustments]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[StockAdjustments] (
        [PublicId] uniqueidentifier NOT NULL,
        [ProductId] uniqueidentifier NOT NULL,
        [Delta] int NOT NULL,
        [Reason] nvarchar(200) NULL,
        [ReferenceType] nvarchar(40) NULL,
        [ReferenceId] uniqueidentifier NULL,
        [ActorId] uniqueidentifier NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        CONSTRAINT [PK_StockAdjustments] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[SubscriptionEntitlements]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SubscriptionEntitlements] (
        [PlanId] uniqueidentifier NOT NULL,
        [EntitlementKey] nvarchar(40) NOT NULL,
        [LimitValue] int NULL,
        [IsUnlimited] bit NOT NULL,
        [TextValue] nvarchar(100) NULL,
        [DisplayOrder] int NOT NULL,
        CONSTRAINT [PK_SubscriptionEntitlements] PRIMARY KEY CLUSTERED ([PlanId], [EntitlementKey]),
        CONSTRAINT [CK_SubscriptionEntitlements_Limit] CHECK ([LimitValue] IS NULL OR [LimitValue]>=(0) AND [IsUnlimited]=(0))
    );
END
GO

IF OBJECT_ID(N'[dbo].[SubscriptionInvoices]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SubscriptionInvoices] (
        [PublicId] uniqueidentifier NOT NULL,
        [SubscriptionId] uniqueidentifier NOT NULL,
        [InvoiceNumber] nvarchar(30) NOT NULL,
        [Amount] decimal(18,4) NOT NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [TaxAmount] decimal(18,4) NOT NULL,
        [Total] decimal(18,4) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [PeriodStart] datetime2(7) NOT NULL,
        [PeriodEnd] datetime2(7) NOT NULL,
        [IssuedAt] datetime2(7) NOT NULL,
        [DueAt] datetime2(7) NOT NULL,
        [PaidAt] datetime2(7) NULL,
        [ExternalRef] nvarchar(100) NULL,
        [ManualPaymentReason] nvarchar(400) NULL,
        [MarkedPaidBy] uniqueidentifier NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_SubscriptionInvoices] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SubscriptionInvoices_Amounts] CHECK ([Amount]>=(0) AND [TaxAmount]>=(0) AND [Total]>=(0)),
        CONSTRAINT [CK_SubscriptionInvoices_Status] CHECK ([Status]='Overdue' OR [Status]='Void' OR [Status]='Paid' OR [Status]='Issued' OR [Status]='Draft')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SubscriptionPayments]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SubscriptionPayments] (
        [PublicId] uniqueidentifier NOT NULL,
        [InvoiceId] uniqueidentifier NOT NULL,
        [Provider] nvarchar(40) NOT NULL,
        [ProviderRef] nvarchar(100) NOT NULL,
        [Amount] decimal(18,4) NOT NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [OccurredAt] datetime2(7) NOT NULL,
        [SignatureValid] bit NOT NULL,
        [IdempotencyKey] nvarchar(64) NULL,
        [RawPayload] nvarchar(4000) NULL,
        [RowVersion] rowversion NOT NULL,
        CONSTRAINT [PK_SubscriptionPayments] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SubscriptionPayments_Status] CHECK ([Status]='Failed' OR [Status]='Succeeded' OR [Status]='Pending')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SubscriptionPlans]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SubscriptionPlans] (
        [PublicId] uniqueidentifier NOT NULL,
        [Code] nvarchar(40) NOT NULL,
        [Name] nvarchar(100) NOT NULL,
        [PriceAmount] decimal(18,4) NULL,
        [CurrencyCode] nvarchar(3) NOT NULL,
        [BillingPeriod] nvarchar(40) NOT NULL,
        [IsSalesAssisted] bit NOT NULL,
        [IsActive] bit NOT NULL,
        [SortOrder] int NOT NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_SubscriptionPlans] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SubscriptionPlans_BillingPeriod] CHECK ([BillingPeriod]='Yearly' OR [BillingPeriod]='Quarterly' OR [BillingPeriod]='Monthly'),
        CONSTRAINT [CK_SubscriptionPlans_Price] CHECK ([PriceAmount] IS NULL OR [PriceAmount]>=(0))
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierAudiencePolicies]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierAudiencePolicies] (
        [SupplierId] uniqueidentifier NOT NULL,
        [Audience] nvarchar(40) NOT NULL,
        [AppliesTo] nvarchar(40) NOT NULL,
        [Visibility] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_SupplierAudiencePolicies] PRIMARY KEY CLUSTERED ([SupplierId]),
        CONSTRAINT [CK_SupplierAudiencePolicies_AppliesTo] CHECK ([AppliesTo]='SelectedProducts' OR [AppliesTo]='AllProducts'),
        CONSTRAINT [CK_SupplierAudiencePolicies_Audience] CHECK ([Audience]='Designers' OR [Audience]='Everyone' OR [Audience]='SourcingAgents' OR [Audience]='Merchandisers' OR [Audience]='Manufacturers' OR [Audience]='Brands'),
        CONSTRAINT [CK_SupplierAudiencePolicies_Visibility] CHECK ([Visibility]='FullDetails' OR [Visibility]='Prices')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierBadges]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierBadges] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [BadgeKey] nvarchar(40) NOT NULL,
        [Label] nvarchar(80) NULL,
        [GrantedAt] datetime2(7) NOT NULL,
        [Reason] nvarchar(200) NULL,
        CONSTRAINT [PK_SupplierBadges] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierCategories]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierCategories] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [CategoryId] uniqueidentifier NOT NULL,
        [SpecialtyLevel] nvarchar(40) NOT NULL,
        [Quotable] bit NOT NULL,
        CONSTRAINT [PK_SupplierCategories] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SupplierCategories_SpecialtyLevel] CHECK ([SpecialtyLevel]='Secondary' OR [SpecialtyLevel]='Primary')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierProfiles]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierProfiles] (
        [SupplierId] uniqueidentifier NOT NULL,
        [ContactPerson] nvarchar(160) NULL,
        [Phone] nvarchar(30) NULL,
        [Email] nvarchar(160) NULL,
        [Website] nvarchar(300) NULL,
        [OperationAddress] nvarchar(300) NULL,
        [CorporateAddress] nvarchar(300) NULL,
        [Latitude] real NULL,
        [Longitude] real NULL,
        CONSTRAINT [PK_SupplierProfiles] PRIMARY KEY CLUSTERED ([SupplierId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierPublicPageConfigs]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierPublicPageConfigs] (
        [SupplierId] uniqueidentifier NOT NULL,
        [HeroHeadline] nvarchar(200) NULL,
        [HeroImageMediaId] uniqueidentifier NULL,
        [ShowProducts] bit NOT NULL,
        [ShowProjects] bit NOT NULL,
        [ShowReviews] bit NOT NULL,
        [ShowPolicies] bit NOT NULL,
        [PrimaryCtaLabel] nvarchar(60) NULL,
        [CustomSections] nvarchar(max) NULL,
        CONSTRAINT [PK_SupplierPublicPageConfigs] PRIMARY KEY CLUSTERED ([SupplierId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Suppliers]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Suppliers] (
        [PublicId] uniqueidentifier NOT NULL,
        [OrganizationId] uniqueidentifier NULL,
        [Slug] nvarchar(160) NOT NULL,
        [DisplayName] nvarchar(200) NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [VerificationState] nvarchar(40) NOT NULL,
        [Story] nvarchar(max) NULL,
        [LogoMediaId] uniqueidentifier NULL,
        [BannerMediaId] uniqueidentifier NULL,
        [FoundedYear] int NULL,
        [EmployeeBand] nvarchar(30) NULL,
        [DefaultAudiencePolicy] nvarchar(40) NOT NULL,
        [ServiceRadiusKm] int NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_Suppliers] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_Suppliers_Status] CHECK ([Status]='Closed' OR [Status]='Suspended' OR [Status]='Active' OR [Status]='PendingVerification' OR [Status]='Draft'),
        CONSTRAINT [CK_Suppliers_VerificationState] CHECK ([VerificationState]='Expired' OR [VerificationState]='Rejected' OR [VerificationState]='Verified' OR [VerificationState]='Pending' OR [VerificationState]='Unverified')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierServiceAreas]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierServiceAreas] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [DistrictCode] nvarchar(20) NOT NULL,
        [IsDefault] bit NOT NULL,
        [RadiusKm] int NULL,
        CONSTRAINT [PK_SupplierServiceAreas] PRIMARY KEY CLUSTERED ([PublicId])
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierSubscriptions]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierSubscriptions] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [PlanId] uniqueidentifier NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [CurrentPeriodStart] datetime2(7) NOT NULL,
        [CurrentPeriodEnd] datetime2(7) NOT NULL,
        [GraceEndsAt] datetime2(7) NULL,
        [CancelledAt] datetime2(7) NULL,
        [CancelReason] nvarchar(400) NULL,
        [AutoRenew] bit NOT NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_SupplierSubscriptions] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SupplierSubscriptions_Status] CHECK ([Status]='Expired' OR [Status]='Cancelled' OR [Status]='Suspended' OR [Status]='GracePeriod' OR [Status]='PastDue' OR [Status]='Active' OR [Status]='Trial')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SupplierVerifications]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SupplierVerifications] (
        [PublicId] uniqueidentifier NOT NULL,
        [SupplierId] uniqueidentifier NOT NULL,
        [RequestedAt] datetime2(7) NOT NULL,
        [RequestedBy] uniqueidentifier NULL,
        [DocumentSetId] uniqueidentifier NULL,
        [DecisionAt] datetime2(7) NULL,
        [DecisionBy] uniqueidentifier NULL,
        [Decision] nvarchar(40) NOT NULL,
        [Reason] nvarchar(400) NULL,
        [ExpiresAt] datetime2(7) NULL,
        CONSTRAINT [PK_SupplierVerifications] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_SupplierVerifications_Decision] CHECK ([Decision]='Rejected' OR [Decision]='Approved' OR [Decision]='None')
    );
END
GO

IF OBJECT_ID(N'[dbo].[SystemSettings]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[SystemSettings] (
        [Key] nvarchar(100) NOT NULL,
        [Value] nvarchar(max) NOT NULL,
        [ValueType] nvarchar(40) NOT NULL,
        [IsSecret] bit NOT NULL,
        [UpdatedBy] uniqueidentifier NULL,
        CONSTRAINT [PK_SystemSettings] PRIMARY KEY CLUSTERED ([Key]),
        CONSTRAINT [CK_SystemSettings_ValueType] CHECK ([ValueType]='Duration' OR [ValueType]='Json' OR [ValueType]='Boolean' OR [ValueType]='Decimal' OR [ValueType]='Integer' OR [ValueType]='String')
    );
END
GO

IF OBJECT_ID(N'[dbo].[UnitOfMeasures]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[UnitOfMeasures] (
        [PublicId] uniqueidentifier NOT NULL,
        [Code] nvarchar(30) NOT NULL,
        [Name] nvarchar(60) NOT NULL,
        [PluralName] nvarchar(60) NOT NULL,
        [DimensionKind] nvarchar(40) NOT NULL,
        CONSTRAINT [PK_UnitOfMeasures] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_UnitOfMeasures_DimensionKind] CHECK ([DimensionKind]='Time' OR [DimensionKind]='Mass' OR [DimensionKind]='Volume' OR [DimensionKind]='Area' OR [DimensionKind]='Length' OR [DimensionKind]='Count')
    );
END
GO

IF OBJECT_ID(N'[dbo].[UserPreferences]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[UserPreferences] (
        [UserId] uniqueidentifier NOT NULL,
        [Key] nvarchar(80) NOT NULL,
        [Value] nvarchar(400) NOT NULL,
        CONSTRAINT [PK_UserPreferences] PRIMARY KEY CLUSTERED ([UserId], [Key])
    );
END
GO

IF OBJECT_ID(N'[dbo].[UserRoles]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[UserRoles] (
        [UserId] uniqueidentifier NOT NULL,
        [RoleCode] nvarchar(80) NOT NULL,
        CONSTRAINT [PK_UserRoles] PRIMARY KEY CLUSTERED ([UserId], [RoleCode])
    );
END
GO

IF OBJECT_ID(N'[dbo].[Users]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Users] (
        [PublicId] uniqueidentifier NOT NULL,
        [Email] nvarchar(256) NOT NULL,
        [EmailNormalized] nvarchar(256) NOT NULL,
        [EmailConfirmedAt] datetime2(7) NULL,
        [PasswordHash] nvarchar(max) NOT NULL,
        [FirstName] nvarchar(100) NOT NULL,
        [LastName] nvarchar(100) NOT NULL,
        [Phone] nvarchar(30) NULL,
        [PhoneNumberConfirmedAt] datetime2(7) NULL,
        [LockoutEndsAt] datetime2(7) NULL,
        [FailedAccessCount] int NOT NULL,
        [Status] nvarchar(40) NOT NULL,
        [TwoFactorEnabled] bit NOT NULL,
        [PreferredLocale] nvarchar(10) NOT NULL,
        [DeactivatedAt] datetime2(7) NULL,
        [RowVersion] rowversion NOT NULL,
        [CreatedAt] datetime2(7) NOT NULL,
        [CreatedBy] uniqueidentifier NULL,
        [UpdatedAt] datetime2(7) NULL,
        [UpdatedBy] uniqueidentifier NULL,
        [LockoutEpisode] int NOT NULL CONSTRAINT [DF__Users__LockoutEp__245D67DE] DEFAULT ((0)),
        [TwoFactorSecret] nvarchar(64) NULL,
        CONSTRAINT [PK_Users] PRIMARY KEY CLUSTERED ([PublicId]),
        CONSTRAINT [CK_Users_FailedAccessCount] CHECK ([FailedAccessCount]>=(0)),
        CONSTRAINT [CK_Users_LockoutEpisode] CHECK ([LockoutEpisode]>=(0)),
        CONSTRAINT [CK_Users_Status] CHECK ([Status]='Deleted' OR [Status]='Suspended' OR [Status]='Active')
    );
END
GO

-- ---------------------------------------------------------------- INDEXES
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Addresses_CountryCode' AND object_id = OBJECT_ID(N'[dbo].[Addresses]'))
    CREATE NONCLUSTERED INDEX [IX_Addresses_CountryCode] ON [dbo].[Addresses] ([CountryCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Addresses_District' AND object_id = OBJECT_ID(N'[dbo].[Addresses]'))
    CREATE NONCLUSTERED INDEX [IX_Addresses_District] ON [dbo].[Addresses] ([District]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Addresses_OrganizationId' AND object_id = OBJECT_ID(N'[dbo].[Addresses]'))
    CREATE NONCLUSTERED INDEX [IX_Addresses_OrganizationId] ON [dbo].[Addresses] ([OrganizationId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Addresses_Province' AND object_id = OBJECT_ID(N'[dbo].[Addresses]'))
    CREATE NONCLUSTERED INDEX [IX_Addresses_Province] ON [dbo].[Addresses] ([Province]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Addresses_UserId' AND object_id = OBJECT_ID(N'[dbo].[Addresses]'))
    CREATE NONCLUSTERED INDEX [IX_Addresses_UserId] ON [dbo].[Addresses] ([UserId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AttributeDefinitions_Code' AND object_id = OBJECT_ID(N'[dbo].[AttributeDefinitions]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_AttributeDefinitions_Code] ON [dbo].[AttributeDefinitions] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AttributeDefinitions_UnitOfMeasureId' AND object_id = OBJECT_ID(N'[dbo].[AttributeDefinitions]'))
    CREATE NONCLUSTERED INDEX [IX_AttributeDefinitions_UnitOfMeasureId] ON [dbo].[AttributeDefinitions] ([UnitOfMeasureId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AttributeOptions_AttributeId_Code' AND object_id = OBJECT_ID(N'[dbo].[AttributeOptions]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_AttributeOptions_AttributeId_Code] ON [dbo].[AttributeOptions] ([AttributeId], [Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AuditLogs_Action_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[AuditLogs]'))
    CREATE NONCLUSTERED INDEX [IX_AuditLogs_Action_OccurredAt] ON [dbo].[AuditLogs] ([Action], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AuditLogs_ActorId_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[AuditLogs]'))
    CREATE NONCLUSTERED INDEX [IX_AuditLogs_ActorId_OccurredAt] ON [dbo].[AuditLogs] ([ActorId], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AuditLogs_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[AuditLogs]'))
    CREATE NONCLUSTERED INDEX [IX_AuditLogs_OccurredAt] ON [dbo].[AuditLogs] ([OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Brands_Code' AND object_id = OBJECT_ID(N'[dbo].[Brands]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Brands_Code] ON [dbo].[Brands] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Brands_LogoMediaId' AND object_id = OBJECT_ID(N'[dbo].[Brands]'))
    CREATE NONCLUSTERED INDEX [IX_Brands_LogoMediaId] ON [dbo].[Brands] ([LogoMediaId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Categories_MaterializedPath' AND object_id = OBJECT_ID(N'[dbo].[Categories]'))
    CREATE NONCLUSTERED INDEX [IX_Categories_MaterializedPath] ON [dbo].[Categories] ([MaterializedPath]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Categories_ParentId' AND object_id = OBJECT_ID(N'[dbo].[Categories]'))
    CREATE NONCLUSTERED INDEX [IX_Categories_ParentId] ON [dbo].[Categories] ([ParentId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Categories_Slug' AND object_id = OBJECT_ID(N'[dbo].[Categories]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Categories_Slug] ON [dbo].[Categories] ([Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CategoryAttributeDefinitions_AttributeId' AND object_id = OBJECT_ID(N'[dbo].[CategoryAttributeDefinitions]'))
    CREATE NONCLUSTERED INDEX [IX_CategoryAttributeDefinitions_AttributeId] ON [dbo].[CategoryAttributeDefinitions] ([AttributeId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentCategories_Slug' AND object_id = OBJECT_ID(N'[dbo].[ContentCategories]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ContentCategories_Slug] ON [dbo].[ContentCategories] ([Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentItemCategories_CategoryId' AND object_id = OBJECT_ID(N'[dbo].[ContentItemCategories]'))
    CREATE NONCLUSTERED INDEX [IX_ContentItemCategories_CategoryId] ON [dbo].[ContentItemCategories] ([CategoryId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentItems_HeroImageMediaId' AND object_id = OBJECT_ID(N'[dbo].[ContentItems]'))
    CREATE NONCLUSTERED INDEX [IX_ContentItems_HeroImageMediaId] ON [dbo].[ContentItems] ([HeroImageMediaId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentItems_Locale_Slug' AND object_id = OBJECT_ID(N'[dbo].[ContentItems]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ContentItems_Locale_Slug] ON [dbo].[ContentItems] ([Locale], [Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentItems_Status_Kind_PublishedAt' AND object_id = OBJECT_ID(N'[dbo].[ContentItems]'))
    CREATE NONCLUSTERED INDEX [IX_ContentItems_Status_Kind_PublishedAt] ON [dbo].[ContentItems] ([Status], [Kind], [PublishedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentItemTags_TagId' AND object_id = OBJECT_ID(N'[dbo].[ContentItemTags]'))
    CREATE NONCLUSTERED INDEX [IX_ContentItemTags_TagId] ON [dbo].[ContentItemTags] ([TagId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ContentTags_Slug' AND object_id = OBJECT_ID(N'[dbo].[ContentTags]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ContentTags_Slug] ON [dbo].[ContentTags] ([Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Districts_ProvinceCode' AND object_id = OBJECT_ID(N'[dbo].[Districts]'))
    CREATE NONCLUSTERED INDEX [IX_Districts_ProvinceCode] ON [dbo].[Districts] ([ProvinceCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_EmailVerificationTokens_TokenHash' AND object_id = OBJECT_ID(N'[dbo].[EmailVerificationTokens]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_EmailVerificationTokens_TokenHash] ON [dbo].[EmailVerificationTokens] ([TokenHash]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_EmailVerificationTokens_UserId' AND object_id = OBJECT_ID(N'[dbo].[EmailVerificationTokens]'))
    CREATE NONCLUSTERED INDEX [IX_EmailVerificationTokens_UserId] ON [dbo].[EmailVerificationTokens] ([UserId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_IdempotencyKeys_ExpiresAt' AND object_id = OBJECT_ID(N'[dbo].[IdempotencyKeys]'))
    CREATE NONCLUSTERED INDEX [IX_IdempotencyKeys_ExpiresAt] ON [dbo].[IdempotencyKeys] ([ExpiresAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LoginSessions_ExpiresAt' AND object_id = OBJECT_ID(N'[dbo].[LoginSessions]'))
    CREATE NONCLUSTERED INDEX [IX_LoginSessions_ExpiresAt] ON [dbo].[LoginSessions] ([ExpiresAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_LoginSessions_UserId_ExpiresAt' AND object_id = OBJECT_ID(N'[dbo].[LoginSessions]'))
    CREATE NONCLUSTERED INDEX [IX_LoginSessions_UserId_ExpiresAt] ON [dbo].[LoginSessions] ([UserId], [ExpiresAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Manufacturers_Code' AND object_id = OBJECT_ID(N'[dbo].[Manufacturers]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Manufacturers_Code] ON [dbo].[Manufacturers] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_MediaAssets_Status_CreatedAt' AND object_id = OBJECT_ID(N'[dbo].[MediaAssets]'))
    CREATE NONCLUSTERED INDEX [IX_MediaAssets_Status_CreatedAt] ON [dbo].[MediaAssets] ([Status], [CreatedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_MediaAssets_UploadedBy' AND object_id = OBJECT_ID(N'[dbo].[MediaAssets]'))
    CREATE NONCLUSTERED INDEX [IX_MediaAssets_UploadedBy] ON [dbo].[MediaAssets] ([UploadedBy]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_MediaAssets_Sha256' AND object_id = OBJECT_ID(N'[dbo].[MediaAssets]'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_MediaAssets_Sha256] ON [dbo].[MediaAssets] ([Sha256]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_MediaAssets_StorageKey' AND object_id = OBJECT_ID(N'[dbo].[MediaAssets]'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_MediaAssets_StorageKey] ON [dbo].[MediaAssets] ([StorageKey]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_NegotiationMessages_QuoteId_CreatedAt' AND object_id = OBJECT_ID(N'[dbo].[NegotiationMessages]'))
    CREATE NONCLUSTERED INDEX [IX_NegotiationMessages_QuoteId_CreatedAt] ON [dbo].[NegotiationMessages] ([QuoteId], [CreatedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OrganizationMembers_RoleCode' AND object_id = OBJECT_ID(N'[dbo].[OrganizationMembers]'))
    CREATE NONCLUSTERED INDEX [IX_OrganizationMembers_RoleCode] ON [dbo].[OrganizationMembers] ([RoleCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OrganizationMembers_UserId' AND object_id = OBJECT_ID(N'[dbo].[OrganizationMembers]'))
    CREATE NONCLUSTERED INDEX [IX_OrganizationMembers_UserId] ON [dbo].[OrganizationMembers] ([UserId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Organizations_PrimaryAddressId' AND object_id = OBJECT_ID(N'[dbo].[Organizations]'))
    CREATE NONCLUSTERED INDEX [IX_Organizations_PrimaryAddressId] ON [dbo].[Organizations] ([PrimaryAddressId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OutboxMessages_Status_NextAttemptAt' AND object_id = OBJECT_ID(N'[dbo].[OutboxMessages]'))
    CREATE NONCLUSTERED INDEX [IX_OutboxMessages_Status_NextAttemptAt] ON [dbo].[OutboxMessages] ([Status], [NextAttemptAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PasswordResetTokens_UserId_TokenHash' AND object_id = OBJECT_ID(N'[dbo].[PasswordResetTokens]'))
    CREATE NONCLUSTERED INDEX [IX_PasswordResetTokens_UserId_TokenHash] ON [dbo].[PasswordResetTokens] ([UserId], [TokenHash]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductAttributeValues_AttributeId' AND object_id = OBJECT_ID(N'[dbo].[ProductAttributeValues]'))
    CREATE NONCLUSTERED INDEX [IX_ProductAttributeValues_AttributeId] ON [dbo].[ProductAttributeValues] ([AttributeId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductAttributeValues_OptionId' AND object_id = OBJECT_ID(N'[dbo].[ProductAttributeValues]'))
    CREATE NONCLUSTERED INDEX [IX_ProductAttributeValues_OptionId] ON [dbo].[ProductAttributeValues] ([OptionId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductAttributeValues_ProductId_AttributeId' AND object_id = OBJECT_ID(N'[dbo].[ProductAttributeValues]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ProductAttributeValues_ProductId_AttributeId] ON [dbo].[ProductAttributeValues] ([ProductId], [AttributeId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductMedia_MediaAssetId' AND object_id = OBJECT_ID(N'[dbo].[ProductMedia]'))
    CREATE NONCLUSTERED INDEX [IX_ProductMedia_MediaAssetId] ON [dbo].[ProductMedia] ([MediaAssetId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductMedia_ProductId_SortOrder' AND object_id = OBJECT_ID(N'[dbo].[ProductMedia]'))
    CREATE NONCLUSTERED INDEX [IX_ProductMedia_ProductId_SortOrder] ON [dbo].[ProductMedia] ([ProductId], [SortOrder]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductPriceHistory_ProductId_ChangedAt' AND object_id = OBJECT_ID(N'[dbo].[ProductPriceHistory]'))
    CREATE NONCLUSTERED INDEX [IX_ProductPriceHistory_ProductId_ChangedAt] ON [dbo].[ProductPriceHistory] ([ProductId], [ChangedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductPrices_ProductId' AND object_id = OBJECT_ID(N'[dbo].[ProductPrices]'))
    CREATE NONCLUSTERED INDEX [IX_ProductPrices_ProductId] ON [dbo].[ProductPrices] ([ProductId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductPrices_ProductId_CurrencyCode' AND object_id = OBJECT_ID(N'[dbo].[ProductPrices]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ProductPrices_ProductId_CurrencyCode] ON [dbo].[ProductPrices] ([ProductId], [CurrencyCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_BrandId' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE NONCLUSTERED INDEX [IX_Products_BrandId] ON [dbo].[Products] ([BrandId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_CategoryId' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE NONCLUSTERED INDEX [IX_Products_CategoryId] ON [dbo].[Products] ([CategoryId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_ManufacturerId' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE NONCLUSTERED INDEX [IX_Products_ManufacturerId] ON [dbo].[Products] ([ManufacturerId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_Slug' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Products_Slug] ON [dbo].[Products] ([Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_Status' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE NONCLUSTERED INDEX [IX_Products_Status] ON [dbo].[Products] ([Status]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Products_SupplierId_Sku' AND object_id = OBJECT_ID(N'[dbo].[Products]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Products_SupplierId_Sku] ON [dbo].[Products] ([SupplierId], [Sku]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ProductStocks_ProductId' AND object_id = OBJECT_ID(N'[dbo].[ProductStocks]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_ProductStocks_ProductId] ON [dbo].[ProductStocks] ([ProductId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrderItems_ProductId' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrderItems]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrderItems_ProductId] ON [dbo].[PurchaseOrderItems] ([ProductId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrderItems_PurchaseOrderId_LineNumber' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrderItems]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_PurchaseOrderItems_PurchaseOrderId_LineNumber] ON [dbo].[PurchaseOrderItems] ([PurchaseOrderId], [LineNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrderItems_UnitOfMeasureId' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrderItems]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrderItems_UnitOfMeasureId] ON [dbo].[PurchaseOrderItems] ([UnitOfMeasureId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_BuyerOrganizationId_CreatedAt' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrders_BuyerOrganizationId_CreatedAt] ON [dbo].[PurchaseOrders] ([BuyerOrganizationId], [CreatedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_OrderNumber' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_PurchaseOrders_OrderNumber] ON [dbo].[PurchaseOrders] ([OrderNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_QuoteId' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_PurchaseOrders_QuoteId] ON [dbo].[PurchaseOrders] ([QuoteId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_QuoteRevisionId' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrders_QuoteRevisionId] ON [dbo].[PurchaseOrders] ([QuoteRevisionId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_RfqId' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrders_RfqId] ON [dbo].[PurchaseOrders] ([RfqId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrders_SupplierId_CreatedAt' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrders]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrders_SupplierId_CreatedAt] ON [dbo].[PurchaseOrders] ([SupplierId], [CreatedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PurchaseOrderStatusHistories_PurchaseOrderId_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[PurchaseOrderStatusHistories]'))
    CREATE NONCLUSTERED INDEX [IX_PurchaseOrderStatusHistories_PurchaseOrderId_OccurredAt] ON [dbo].[PurchaseOrderStatusHistories] ([PurchaseOrderId], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisionItems_ProductId' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisionItems]'))
    CREATE NONCLUSTERED INDEX [IX_QuoteRevisionItems_ProductId] ON [dbo].[QuoteRevisionItems] ([ProductId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisionItems_RevisionId' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisionItems]'))
    CREATE NONCLUSTERED INDEX [IX_QuoteRevisionItems_RevisionId] ON [dbo].[QuoteRevisionItems] ([RevisionId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisionItems_RfqItemId' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisionItems]'))
    CREATE NONCLUSTERED INDEX [IX_QuoteRevisionItems_RfqItemId] ON [dbo].[QuoteRevisionItems] ([RfqItemId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisionItems_UnitOfMeasureId' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisionItems]'))
    CREATE NONCLUSTERED INDEX [IX_QuoteRevisionItems_UnitOfMeasureId] ON [dbo].[QuoteRevisionItems] ([UnitOfMeasureId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisions_PreviousRevisionId' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisions]'))
    CREATE NONCLUSTERED INDEX [IX_QuoteRevisions_PreviousRevisionId] ON [dbo].[QuoteRevisions] ([PreviousRevisionId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_QuoteRevisions_QuoteId_RevisionNumber' AND object_id = OBJECT_ID(N'[dbo].[QuoteRevisions]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_QuoteRevisions_QuoteId_RevisionNumber] ON [dbo].[QuoteRevisions] ([QuoteId], [RevisionNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Quotes_QuoteNumber' AND object_id = OBJECT_ID(N'[dbo].[Quotes]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Quotes_QuoteNumber] ON [dbo].[Quotes] ([QuoteNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Quotes_RfqId_SupplierId' AND object_id = OBJECT_ID(N'[dbo].[Quotes]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Quotes_RfqId_SupplierId] ON [dbo].[Quotes] ([RfqId], [SupplierId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Quotes_RfqMatchId' AND object_id = OBJECT_ID(N'[dbo].[Quotes]'))
    CREATE NONCLUSTERED INDEX [IX_Quotes_RfqMatchId] ON [dbo].[Quotes] ([RfqMatchId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Quotes_SupplierId' AND object_id = OBJECT_ID(N'[dbo].[Quotes]'))
    CREATE NONCLUSTERED INDEX [IX_Quotes_SupplierId] ON [dbo].[Quotes] ([SupplierId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RefreshSessions_RotatedToId' AND object_id = OBJECT_ID(N'[dbo].[RefreshSessions]'))
    CREATE NONCLUSTERED INDEX [IX_RefreshSessions_RotatedToId] ON [dbo].[RefreshSessions] ([RotatedToId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RefreshSessions_SessionId' AND object_id = OBJECT_ID(N'[dbo].[RefreshSessions]'))
    CREATE NONCLUSTERED INDEX [IX_RefreshSessions_SessionId] ON [dbo].[RefreshSessions] ([SessionId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_RefreshSessions_TokenHash' AND object_id = OBJECT_ID(N'[dbo].[RefreshSessions]'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_RefreshSessions_TokenHash] ON [dbo].[RefreshSessions] ([TokenHash]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RegistrationDraftCategories_DraftId_Slug' AND object_id = OBJECT_ID(N'[dbo].[RegistrationDraftCategories]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_RegistrationDraftCategories_DraftId_Slug] ON [dbo].[RegistrationDraftCategories] ([DraftId], [Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RegistrationDrafts_ExpiresAtUtc' AND object_id = OBJECT_ID(N'[dbo].[RegistrationDrafts]'))
    CREATE NONCLUSTERED INDEX [IX_RegistrationDrafts_ExpiresAtUtc] ON [dbo].[RegistrationDrafts] ([ExpiresAtUtc]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RegistrationDrafts_TokenHash' AND object_id = OBJECT_ID(N'[dbo].[RegistrationDrafts]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_RegistrationDrafts_TokenHash] ON [dbo].[RegistrationDrafts] ([TokenHash]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RegistrationDrafts_UserId' AND object_id = OBJECT_ID(N'[dbo].[RegistrationDrafts]'))
    CREATE NONCLUSTERED INDEX [IX_RegistrationDrafts_UserId] ON [dbo].[RegistrationDrafts] ([UserId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQItems_CategoryId' AND object_id = OBJECT_ID(N'[dbo].[RFQItems]'))
    CREATE NONCLUSTERED INDEX [IX_RFQItems_CategoryId] ON [dbo].[RFQItems] ([CategoryId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQItems_ProductId' AND object_id = OBJECT_ID(N'[dbo].[RFQItems]'))
    CREATE NONCLUSTERED INDEX [IX_RFQItems_ProductId] ON [dbo].[RFQItems] ([ProductId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQItems_RfqId_LineNumber' AND object_id = OBJECT_ID(N'[dbo].[RFQItems]'))
    CREATE NONCLUSTERED INDEX [IX_RFQItems_RfqId_LineNumber] ON [dbo].[RFQItems] ([RfqId], [LineNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQItems_UnitOfMeasureId' AND object_id = OBJECT_ID(N'[dbo].[RFQItems]'))
    CREATE NONCLUSTERED INDEX [IX_RFQItems_UnitOfMeasureId] ON [dbo].[RFQItems] ([UnitOfMeasureId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQMatches_RfqId_SupplierId' AND object_id = OBJECT_ID(N'[dbo].[RFQMatches]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_RFQMatches_RfqId_SupplierId] ON [dbo].[RFQMatches] ([RfqId], [SupplierId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQMatches_SupplierId' AND object_id = OBJECT_ID(N'[dbo].[RFQMatches]'))
    CREATE NONCLUSTERED INDEX [IX_RFQMatches_SupplierId] ON [dbo].[RFQMatches] ([SupplierId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQs_OrganizationId_Status' AND object_id = OBJECT_ID(N'[dbo].[RFQs]'))
    CREATE NONCLUSTERED INDEX [IX_RFQs_OrganizationId_Status] ON [dbo].[RFQs] ([OrganizationId], [Status]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQs_ReferenceCode' AND object_id = OBJECT_ID(N'[dbo].[RFQs]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_RFQs_ReferenceCode] ON [dbo].[RFQs] ([ReferenceCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RFQStatusHistory_RfqId_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[RFQStatusHistory]'))
    CREATE NONCLUSTERED INDEX [IX_RFQStatusHistory_RfqId_OccurredAt] ON [dbo].[RFQStatusHistory] ([RfqId], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RolePermissions_PermissionCode' AND object_id = OBJECT_ID(N'[dbo].[RolePermissions]'))
    CREATE NONCLUSTERED INDEX [IX_RolePermissions_PermissionCode] ON [dbo].[RolePermissions] ([PermissionCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SecurityEvents_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[SecurityEvents]'))
    CREATE NONCLUSTERED INDEX [IX_SecurityEvents_OccurredAt] ON [dbo].[SecurityEvents] ([OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SecurityEvents_UserId_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[SecurityEvents]'))
    CREATE NONCLUSTERED INDEX [IX_SecurityEvents_UserId_OccurredAt] ON [dbo].[SecurityEvents] ([UserId], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_StateTransitions_PermissionCode' AND object_id = OBJECT_ID(N'[dbo].[StateTransitions]'))
    CREATE NONCLUSTERED INDEX [IX_StateTransitions_PermissionCode] ON [dbo].[StateTransitions] ([PermissionCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_StockAdjustments_ProductId_OccurredAt' AND object_id = OBJECT_ID(N'[dbo].[StockAdjustments]'))
    CREATE NONCLUSTERED INDEX [IX_StockAdjustments_ProductId_OccurredAt] ON [dbo].[StockAdjustments] ([ProductId], [OccurredAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionInvoices_InvoiceNumber' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionInvoices]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SubscriptionInvoices_InvoiceNumber] ON [dbo].[SubscriptionInvoices] ([InvoiceNumber]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionInvoices_Status_IssuedAt' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionInvoices]'))
    CREATE NONCLUSTERED INDEX [IX_SubscriptionInvoices_Status_IssuedAt] ON [dbo].[SubscriptionInvoices] ([Status], [IssuedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionInvoices_SubscriptionId_IssuedAt' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionInvoices]'))
    CREATE NONCLUSTERED INDEX [IX_SubscriptionInvoices_SubscriptionId_IssuedAt] ON [dbo].[SubscriptionInvoices] ([SubscriptionId], [IssuedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionPayments_InvoiceId' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionPayments]'))
    CREATE NONCLUSTERED INDEX [IX_SubscriptionPayments_InvoiceId] ON [dbo].[SubscriptionPayments] ([InvoiceId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionPayments_Provider_ProviderRef' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionPayments]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SubscriptionPayments_Provider_ProviderRef] ON [dbo].[SubscriptionPayments] ([Provider], [ProviderRef]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionPlans_Code' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionPlans]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SubscriptionPlans_Code] ON [dbo].[SubscriptionPlans] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SubscriptionPlans_IsActive_SortOrder' AND object_id = OBJECT_ID(N'[dbo].[SubscriptionPlans]'))
    CREATE NONCLUSTERED INDEX [IX_SubscriptionPlans_IsActive_SortOrder] ON [dbo].[SubscriptionPlans] ([IsActive], [SortOrder]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierBadges_SupplierId_BadgeKey' AND object_id = OBJECT_ID(N'[dbo].[SupplierBadges]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SupplierBadges_SupplierId_BadgeKey] ON [dbo].[SupplierBadges] ([SupplierId], [BadgeKey]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierCategories_CategoryId' AND object_id = OBJECT_ID(N'[dbo].[SupplierCategories]'))
    CREATE NONCLUSTERED INDEX [IX_SupplierCategories_CategoryId] ON [dbo].[SupplierCategories] ([CategoryId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierCategories_SupplierId_CategoryId' AND object_id = OBJECT_ID(N'[dbo].[SupplierCategories]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SupplierCategories_SupplierId_CategoryId] ON [dbo].[SupplierCategories] ([SupplierId], [CategoryId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Suppliers_BannerMediaId' AND object_id = OBJECT_ID(N'[dbo].[Suppliers]'))
    CREATE NONCLUSTERED INDEX [IX_Suppliers_BannerMediaId] ON [dbo].[Suppliers] ([BannerMediaId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Suppliers_LogoMediaId' AND object_id = OBJECT_ID(N'[dbo].[Suppliers]'))
    CREATE NONCLUSTERED INDEX [IX_Suppliers_LogoMediaId] ON [dbo].[Suppliers] ([LogoMediaId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Suppliers_OrganizationId' AND object_id = OBJECT_ID(N'[dbo].[Suppliers]'))
    CREATE NONCLUSTERED INDEX [IX_Suppliers_OrganizationId] ON [dbo].[Suppliers] ([OrganizationId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Suppliers_Slug' AND object_id = OBJECT_ID(N'[dbo].[Suppliers]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_Suppliers_Slug] ON [dbo].[Suppliers] ([Slug]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Suppliers_Status' AND object_id = OBJECT_ID(N'[dbo].[Suppliers]'))
    CREATE NONCLUSTERED INDEX [IX_Suppliers_Status] ON [dbo].[Suppliers] ([Status]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierServiceAreas_DistrictCode' AND object_id = OBJECT_ID(N'[dbo].[SupplierServiceAreas]'))
    CREATE NONCLUSTERED INDEX [IX_SupplierServiceAreas_DistrictCode] ON [dbo].[SupplierServiceAreas] ([DistrictCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierServiceAreas_SupplierId_DistrictCode' AND object_id = OBJECT_ID(N'[dbo].[SupplierServiceAreas]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_SupplierServiceAreas_SupplierId_DistrictCode] ON [dbo].[SupplierServiceAreas] ([SupplierId], [DistrictCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierSubscriptions_PlanId' AND object_id = OBJECT_ID(N'[dbo].[SupplierSubscriptions]'))
    CREATE NONCLUSTERED INDEX [IX_SupplierSubscriptions_PlanId] ON [dbo].[SupplierSubscriptions] ([PlanId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_SupplierSubscriptions_Supplier_NonTerminal' AND object_id = OBJECT_ID(N'[dbo].[SupplierSubscriptions]'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_SupplierSubscriptions_Supplier_NonTerminal] ON [dbo].[SupplierSubscriptions] ([SupplierId]) WHERE ([Status]<>'Cancelled' AND [Status]<>'Expired');
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SupplierVerifications_SupplierId_RequestedAt' AND object_id = OBJECT_ID(N'[dbo].[SupplierVerifications]'))
    CREATE NONCLUSTERED INDEX [IX_SupplierVerifications_SupplierId_RequestedAt] ON [dbo].[SupplierVerifications] ([SupplierId], [RequestedAt]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_UnitOfMeasures_Code' AND object_id = OBJECT_ID(N'[dbo].[UnitOfMeasures]'))
    CREATE UNIQUE NONCLUSTERED INDEX [IX_UnitOfMeasures_Code] ON [dbo].[UnitOfMeasures] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_UserRoles_RoleCode' AND object_id = OBJECT_ID(N'[dbo].[UserRoles]'))
    CREATE NONCLUSTERED INDEX [IX_UserRoles_RoleCode] ON [dbo].[UserRoles] ([RoleCode]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Users_EmailNormalized' AND object_id = OBJECT_ID(N'[dbo].[Users]'))
    CREATE UNIQUE NONCLUSTERED INDEX [UX_Users_EmailNormalized] ON [dbo].[Users] ([EmailNormalized]);
GO

-- ---------------------------------------------------------------- FOREIGN KEYS
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Addresses_Countries_CountryCode')
    ALTER TABLE [dbo].[Addresses] ADD CONSTRAINT [FK_Addresses_Countries_CountryCode] FOREIGN KEY ([CountryCode]) REFERENCES [dbo].[Countries] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Addresses_Districts_District')
    ALTER TABLE [dbo].[Addresses] ADD CONSTRAINT [FK_Addresses_Districts_District] FOREIGN KEY ([District]) REFERENCES [dbo].[Districts] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Addresses_Organizations_OrganizationId')
    ALTER TABLE [dbo].[Addresses] ADD CONSTRAINT [FK_Addresses_Organizations_OrganizationId] FOREIGN KEY ([OrganizationId]) REFERENCES [dbo].[Organizations] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Addresses_Provinces_Province')
    ALTER TABLE [dbo].[Addresses] ADD CONSTRAINT [FK_Addresses_Provinces_Province] FOREIGN KEY ([Province]) REFERENCES [dbo].[Provinces] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Addresses_Users_UserId')
    ALTER TABLE [dbo].[Addresses] ADD CONSTRAINT [FK_Addresses_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_AttributeDefinitions_UnitOfMeasures_UnitOfMeasureId')
    ALTER TABLE [dbo].[AttributeDefinitions] ADD CONSTRAINT [FK_AttributeDefinitions_UnitOfMeasures_UnitOfMeasureId] FOREIGN KEY ([UnitOfMeasureId]) REFERENCES [dbo].[UnitOfMeasures] ([PublicId]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_AttributeOptions_AttributeDefinitions_AttributeId')
    ALTER TABLE [dbo].[AttributeOptions] ADD CONSTRAINT [FK_AttributeOptions_AttributeDefinitions_AttributeId] FOREIGN KEY ([AttributeId]) REFERENCES [dbo].[AttributeDefinitions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Brands_MediaAssets_LogoMediaId')
    ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [FK_Brands_MediaAssets_LogoMediaId] FOREIGN KEY ([LogoMediaId]) REFERENCES [dbo].[MediaAssets] ([PublicId]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Categories_Categories_ParentId')
    ALTER TABLE [dbo].[Categories] ADD CONSTRAINT [FK_Categories_Categories_ParentId] FOREIGN KEY ([ParentId]) REFERENCES [dbo].[Categories] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_CategoryAttributeDefinitions_AttributeDefinitions_AttributeId')
    ALTER TABLE [dbo].[CategoryAttributeDefinitions] ADD CONSTRAINT [FK_CategoryAttributeDefinitions_AttributeDefinitions_AttributeId] FOREIGN KEY ([AttributeId]) REFERENCES [dbo].[AttributeDefinitions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_CategoryAttributeDefinitions_Categories_CategoryId')
    ALTER TABLE [dbo].[CategoryAttributeDefinitions] ADD CONSTRAINT [FK_CategoryAttributeDefinitions_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ContentItemCategories_ContentCategories_CategoryId')
    ALTER TABLE [dbo].[ContentItemCategories] ADD CONSTRAINT [FK_ContentItemCategories_ContentCategories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[ContentCategories] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ContentItemCategories_ContentItems_ContentId')
    ALTER TABLE [dbo].[ContentItemCategories] ADD CONSTRAINT [FK_ContentItemCategories_ContentItems_ContentId] FOREIGN KEY ([ContentId]) REFERENCES [dbo].[ContentItems] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ContentItems_MediaAssets_HeroImageMediaId')
    ALTER TABLE [dbo].[ContentItems] ADD CONSTRAINT [FK_ContentItems_MediaAssets_HeroImageMediaId] FOREIGN KEY ([HeroImageMediaId]) REFERENCES [dbo].[MediaAssets] ([PublicId]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ContentItemTags_ContentItems_ContentId')
    ALTER TABLE [dbo].[ContentItemTags] ADD CONSTRAINT [FK_ContentItemTags_ContentItems_ContentId] FOREIGN KEY ([ContentId]) REFERENCES [dbo].[ContentItems] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ContentItemTags_ContentTags_TagId')
    ALTER TABLE [dbo].[ContentItemTags] ADD CONSTRAINT [FK_ContentItemTags_ContentTags_TagId] FOREIGN KEY ([TagId]) REFERENCES [dbo].[ContentTags] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Districts_Provinces_ProvinceCode')
    ALTER TABLE [dbo].[Districts] ADD CONSTRAINT [FK_Districts_Provinces_ProvinceCode] FOREIGN KEY ([ProvinceCode]) REFERENCES [dbo].[Provinces] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_EmailVerificationTokens_Users_UserId')
    ALTER TABLE [dbo].[EmailVerificationTokens] ADD CONSTRAINT [FK_EmailVerificationTokens_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_LoginSessions_Users_UserId')
    ALTER TABLE [dbo].[LoginSessions] ADD CONSTRAINT [FK_LoginSessions_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_MediaAssets_Users_UploadedBy')
    ALTER TABLE [dbo].[MediaAssets] ADD CONSTRAINT [FK_MediaAssets_Users_UploadedBy] FOREIGN KEY ([UploadedBy]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_NegotiationMessages_Quotes_QuoteId')
    ALTER TABLE [dbo].[NegotiationMessages] ADD CONSTRAINT [FK_NegotiationMessages_Quotes_QuoteId] FOREIGN KEY ([QuoteId]) REFERENCES [dbo].[Quotes] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_NotificationPreferences_Users_UserId')
    ALTER TABLE [dbo].[NotificationPreferences] ADD CONSTRAINT [FK_NotificationPreferences_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_OrganizationMembers_Organizations_OrganizationId')
    ALTER TABLE [dbo].[OrganizationMembers] ADD CONSTRAINT [FK_OrganizationMembers_Organizations_OrganizationId] FOREIGN KEY ([OrganizationId]) REFERENCES [dbo].[Organizations] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_OrganizationMembers_Roles_RoleCode')
    ALTER TABLE [dbo].[OrganizationMembers] ADD CONSTRAINT [FK_OrganizationMembers_Roles_RoleCode] FOREIGN KEY ([RoleCode]) REFERENCES [dbo].[Roles] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_OrganizationMembers_Users_UserId')
    ALTER TABLE [dbo].[OrganizationMembers] ADD CONSTRAINT [FK_OrganizationMembers_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Organizations_Addresses_PrimaryAddressId')
    ALTER TABLE [dbo].[Organizations] ADD CONSTRAINT [FK_Organizations_Addresses_PrimaryAddressId] FOREIGN KEY ([PrimaryAddressId]) REFERENCES [dbo].[Addresses] ([Id]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PasswordResetTokens_Users_UserId')
    ALTER TABLE [dbo].[PasswordResetTokens] ADD CONSTRAINT [FK_PasswordResetTokens_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductAttributeValues_AttributeDefinitions_AttributeId')
    ALTER TABLE [dbo].[ProductAttributeValues] ADD CONSTRAINT [FK_ProductAttributeValues_AttributeDefinitions_AttributeId] FOREIGN KEY ([AttributeId]) REFERENCES [dbo].[AttributeDefinitions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductAttributeValues_AttributeOptions_OptionId')
    ALTER TABLE [dbo].[ProductAttributeValues] ADD CONSTRAINT [FK_ProductAttributeValues_AttributeOptions_OptionId] FOREIGN KEY ([OptionId]) REFERENCES [dbo].[AttributeOptions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductAttributeValues_Products_ProductId')
    ALTER TABLE [dbo].[ProductAttributeValues] ADD CONSTRAINT [FK_ProductAttributeValues_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductMedia_MediaAssets_MediaAssetId')
    ALTER TABLE [dbo].[ProductMedia] ADD CONSTRAINT [FK_ProductMedia_MediaAssets_MediaAssetId] FOREIGN KEY ([MediaAssetId]) REFERENCES [dbo].[MediaAssets] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductMedia_Products_ProductId')
    ALTER TABLE [dbo].[ProductMedia] ADD CONSTRAINT [FK_ProductMedia_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductPriceHistory_Products_ProductId')
    ALTER TABLE [dbo].[ProductPriceHistory] ADD CONSTRAINT [FK_ProductPriceHistory_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductPrices_Products_ProductId')
    ALTER TABLE [dbo].[ProductPrices] ADD CONSTRAINT [FK_ProductPrices_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Products_Brands_BrandId')
    ALTER TABLE [dbo].[Products] ADD CONSTRAINT [FK_Products_Brands_BrandId] FOREIGN KEY ([BrandId]) REFERENCES [dbo].[Brands] ([PublicId]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Products_Categories_CategoryId')
    ALTER TABLE [dbo].[Products] ADD CONSTRAINT [FK_Products_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Products_Manufacturers_ManufacturerId')
    ALTER TABLE [dbo].[Products] ADD CONSTRAINT [FK_Products_Manufacturers_ManufacturerId] FOREIGN KEY ([ManufacturerId]) REFERENCES [dbo].[Manufacturers] ([PublicId]) ON DELETE SET NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Products_Suppliers_SupplierId')
    ALTER TABLE [dbo].[Products] ADD CONSTRAINT [FK_Products_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ProductStocks_Products_ProductId')
    ALTER TABLE [dbo].[ProductStocks] ADD CONSTRAINT [FK_ProductStocks_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrderItems_Products_ProductId')
    ALTER TABLE [dbo].[PurchaseOrderItems] ADD CONSTRAINT [FK_PurchaseOrderItems_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrderItems_PurchaseOrders_PurchaseOrderId')
    ALTER TABLE [dbo].[PurchaseOrderItems] ADD CONSTRAINT [FK_PurchaseOrderItems_PurchaseOrders_PurchaseOrderId] FOREIGN KEY ([PurchaseOrderId]) REFERENCES [dbo].[PurchaseOrders] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrderItems_UnitOfMeasures_UnitOfMeasureId')
    ALTER TABLE [dbo].[PurchaseOrderItems] ADD CONSTRAINT [FK_PurchaseOrderItems_UnitOfMeasures_UnitOfMeasureId] FOREIGN KEY ([UnitOfMeasureId]) REFERENCES [dbo].[UnitOfMeasures] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrders_Organizations_BuyerOrganizationId')
    ALTER TABLE [dbo].[PurchaseOrders] ADD CONSTRAINT [FK_PurchaseOrders_Organizations_BuyerOrganizationId] FOREIGN KEY ([BuyerOrganizationId]) REFERENCES [dbo].[Organizations] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrders_QuoteRevisions_QuoteRevisionId')
    ALTER TABLE [dbo].[PurchaseOrders] ADD CONSTRAINT [FK_PurchaseOrders_QuoteRevisions_QuoteRevisionId] FOREIGN KEY ([QuoteRevisionId]) REFERENCES [dbo].[QuoteRevisions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrders_Quotes_QuoteId')
    ALTER TABLE [dbo].[PurchaseOrders] ADD CONSTRAINT [FK_PurchaseOrders_Quotes_QuoteId] FOREIGN KEY ([QuoteId]) REFERENCES [dbo].[Quotes] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrders_RFQs_RfqId')
    ALTER TABLE [dbo].[PurchaseOrders] ADD CONSTRAINT [FK_PurchaseOrders_RFQs_RfqId] FOREIGN KEY ([RfqId]) REFERENCES [dbo].[RFQs] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrders_Suppliers_SupplierId')
    ALTER TABLE [dbo].[PurchaseOrders] ADD CONSTRAINT [FK_PurchaseOrders_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PurchaseOrderStatusHistories_PurchaseOrders_PurchaseOrderId')
    ALTER TABLE [dbo].[PurchaseOrderStatusHistories] ADD CONSTRAINT [FK_PurchaseOrderStatusHistories_PurchaseOrders_PurchaseOrderId] FOREIGN KEY ([PurchaseOrderId]) REFERENCES [dbo].[PurchaseOrders] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisionItems_Products_ProductId')
    ALTER TABLE [dbo].[QuoteRevisionItems] ADD CONSTRAINT [FK_QuoteRevisionItems_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisionItems_QuoteRevisions_RevisionId')
    ALTER TABLE [dbo].[QuoteRevisionItems] ADD CONSTRAINT [FK_QuoteRevisionItems_QuoteRevisions_RevisionId] FOREIGN KEY ([RevisionId]) REFERENCES [dbo].[QuoteRevisions] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisionItems_RFQItems_RfqItemId')
    ALTER TABLE [dbo].[QuoteRevisionItems] ADD CONSTRAINT [FK_QuoteRevisionItems_RFQItems_RfqItemId] FOREIGN KEY ([RfqItemId]) REFERENCES [dbo].[RFQItems] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisionItems_UnitOfMeasures_UnitOfMeasureId')
    ALTER TABLE [dbo].[QuoteRevisionItems] ADD CONSTRAINT [FK_QuoteRevisionItems_UnitOfMeasures_UnitOfMeasureId] FOREIGN KEY ([UnitOfMeasureId]) REFERENCES [dbo].[UnitOfMeasures] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisions_QuoteRevisions_PreviousRevisionId')
    ALTER TABLE [dbo].[QuoteRevisions] ADD CONSTRAINT [FK_QuoteRevisions_QuoteRevisions_PreviousRevisionId] FOREIGN KEY ([PreviousRevisionId]) REFERENCES [dbo].[QuoteRevisions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_QuoteRevisions_Quotes_QuoteId')
    ALTER TABLE [dbo].[QuoteRevisions] ADD CONSTRAINT [FK_QuoteRevisions_Quotes_QuoteId] FOREIGN KEY ([QuoteId]) REFERENCES [dbo].[Quotes] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Quotes_RFQMatches_RfqMatchId')
    ALTER TABLE [dbo].[Quotes] ADD CONSTRAINT [FK_Quotes_RFQMatches_RfqMatchId] FOREIGN KEY ([RfqMatchId]) REFERENCES [dbo].[RFQMatches] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Quotes_RFQs_RfqId')
    ALTER TABLE [dbo].[Quotes] ADD CONSTRAINT [FK_Quotes_RFQs_RfqId] FOREIGN KEY ([RfqId]) REFERENCES [dbo].[RFQs] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Quotes_Suppliers_SupplierId')
    ALTER TABLE [dbo].[Quotes] ADD CONSTRAINT [FK_Quotes_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RefreshSessions_LoginSessions_SessionId')
    ALTER TABLE [dbo].[RefreshSessions] ADD CONSTRAINT [FK_RefreshSessions_LoginSessions_SessionId] FOREIGN KEY ([SessionId]) REFERENCES [dbo].[LoginSessions] ([Id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RefreshSessions_RefreshSessions_RotatedToId')
    ALTER TABLE [dbo].[RefreshSessions] ADD CONSTRAINT [FK_RefreshSessions_RefreshSessions_RotatedToId] FOREIGN KEY ([RotatedToId]) REFERENCES [dbo].[RefreshSessions] ([Id]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RegistrationDraftCategories_RegistrationDrafts_DraftId')
    ALTER TABLE [dbo].[RegistrationDraftCategories] ADD CONSTRAINT [FK_RegistrationDraftCategories_RegistrationDrafts_DraftId] FOREIGN KEY ([DraftId]) REFERENCES [dbo].[RegistrationDrafts] ([Id]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RegistrationDrafts_Users_UserId')
    ALTER TABLE [dbo].[RegistrationDrafts] ADD CONSTRAINT [FK_RegistrationDrafts_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQItems_Categories_CategoryId')
    ALTER TABLE [dbo].[RFQItems] ADD CONSTRAINT [FK_RFQItems_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQItems_Products_ProductId')
    ALTER TABLE [dbo].[RFQItems] ADD CONSTRAINT [FK_RFQItems_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQItems_RFQs_RfqId')
    ALTER TABLE [dbo].[RFQItems] ADD CONSTRAINT [FK_RFQItems_RFQs_RfqId] FOREIGN KEY ([RfqId]) REFERENCES [dbo].[RFQs] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQItems_UnitOfMeasures_UnitOfMeasureId')
    ALTER TABLE [dbo].[RFQItems] ADD CONSTRAINT [FK_RFQItems_UnitOfMeasures_UnitOfMeasureId] FOREIGN KEY ([UnitOfMeasureId]) REFERENCES [dbo].[UnitOfMeasures] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQMatches_RFQs_RfqId')
    ALTER TABLE [dbo].[RFQMatches] ADD CONSTRAINT [FK_RFQMatches_RFQs_RfqId] FOREIGN KEY ([RfqId]) REFERENCES [dbo].[RFQs] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQMatches_Suppliers_SupplierId')
    ALTER TABLE [dbo].[RFQMatches] ADD CONSTRAINT [FK_RFQMatches_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQs_Organizations_OrganizationId')
    ALTER TABLE [dbo].[RFQs] ADD CONSTRAINT [FK_RFQs_Organizations_OrganizationId] FOREIGN KEY ([OrganizationId]) REFERENCES [dbo].[Organizations] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RFQStatusHistory_RFQs_RfqId')
    ALTER TABLE [dbo].[RFQStatusHistory] ADD CONSTRAINT [FK_RFQStatusHistory_RFQs_RfqId] FOREIGN KEY ([RfqId]) REFERENCES [dbo].[RFQs] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RolePermissions_Permissions_PermissionCode')
    ALTER TABLE [dbo].[RolePermissions] ADD CONSTRAINT [FK_RolePermissions_Permissions_PermissionCode] FOREIGN KEY ([PermissionCode]) REFERENCES [dbo].[Permissions] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_RolePermissions_Roles_RoleCode')
    ALTER TABLE [dbo].[RolePermissions] ADD CONSTRAINT [FK_RolePermissions_Roles_RoleCode] FOREIGN KEY ([RoleCode]) REFERENCES [dbo].[Roles] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_StateTransitions_Permissions_PermissionCode')
    ALTER TABLE [dbo].[StateTransitions] ADD CONSTRAINT [FK_StateTransitions_Permissions_PermissionCode] FOREIGN KEY ([PermissionCode]) REFERENCES [dbo].[Permissions] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_StockAdjustments_Products_ProductId')
    ALTER TABLE [dbo].[StockAdjustments] ADD CONSTRAINT [FK_StockAdjustments_Products_ProductId] FOREIGN KEY ([ProductId]) REFERENCES [dbo].[Products] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SubscriptionEntitlements_SubscriptionPlans_PlanId')
    ALTER TABLE [dbo].[SubscriptionEntitlements] ADD CONSTRAINT [FK_SubscriptionEntitlements_SubscriptionPlans_PlanId] FOREIGN KEY ([PlanId]) REFERENCES [dbo].[SubscriptionPlans] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SubscriptionInvoices_SupplierSubscriptions_SubscriptionId')
    ALTER TABLE [dbo].[SubscriptionInvoices] ADD CONSTRAINT [FK_SubscriptionInvoices_SupplierSubscriptions_SubscriptionId] FOREIGN KEY ([SubscriptionId]) REFERENCES [dbo].[SupplierSubscriptions] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SubscriptionPayments_SubscriptionInvoices_InvoiceId')
    ALTER TABLE [dbo].[SubscriptionPayments] ADD CONSTRAINT [FK_SubscriptionPayments_SubscriptionInvoices_InvoiceId] FOREIGN KEY ([InvoiceId]) REFERENCES [dbo].[SubscriptionInvoices] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierAudiencePolicies_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierAudiencePolicies] ADD CONSTRAINT [FK_SupplierAudiencePolicies_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierBadges_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierBadges] ADD CONSTRAINT [FK_SupplierBadges_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierCategories_Categories_CategoryId')
    ALTER TABLE [dbo].[SupplierCategories] ADD CONSTRAINT [FK_SupplierCategories_Categories_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierCategories_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierCategories] ADD CONSTRAINT [FK_SupplierCategories_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierProfiles_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierProfiles] ADD CONSTRAINT [FK_SupplierProfiles_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierPublicPageConfigs_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierPublicPageConfigs] ADD CONSTRAINT [FK_SupplierPublicPageConfigs_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]) ON DELETE CASCADE;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Suppliers_MediaAssets_BannerMediaId')
    ALTER TABLE [dbo].[Suppliers] ADD CONSTRAINT [FK_Suppliers_MediaAssets_BannerMediaId] FOREIGN KEY ([BannerMediaId]) REFERENCES [dbo].[MediaAssets] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Suppliers_MediaAssets_LogoMediaId')
    ALTER TABLE [dbo].[Suppliers] ADD CONSTRAINT [FK_Suppliers_MediaAssets_LogoMediaId] FOREIGN KEY ([LogoMediaId]) REFERENCES [dbo].[MediaAssets] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Suppliers_Organizations_OrganizationId')
    ALTER TABLE [dbo].[Suppliers] ADD CONSTRAINT [FK_Suppliers_Organizations_OrganizationId] FOREIGN KEY ([OrganizationId]) REFERENCES [dbo].[Organizations] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierServiceAreas_Districts_DistrictCode')
    ALTER TABLE [dbo].[SupplierServiceAreas] ADD CONSTRAINT [FK_SupplierServiceAreas_Districts_DistrictCode] FOREIGN KEY ([DistrictCode]) REFERENCES [dbo].[Districts] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierServiceAreas_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierServiceAreas] ADD CONSTRAINT [FK_SupplierServiceAreas_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierSubscriptions_SubscriptionPlans_PlanId')
    ALTER TABLE [dbo].[SupplierSubscriptions] ADD CONSTRAINT [FK_SupplierSubscriptions_SubscriptionPlans_PlanId] FOREIGN KEY ([PlanId]) REFERENCES [dbo].[SubscriptionPlans] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierSubscriptions_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierSubscriptions] ADD CONSTRAINT [FK_SupplierSubscriptions_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_SupplierVerifications_Suppliers_SupplierId')
    ALTER TABLE [dbo].[SupplierVerifications] ADD CONSTRAINT [FK_SupplierVerifications_Suppliers_SupplierId] FOREIGN KEY ([SupplierId]) REFERENCES [dbo].[Suppliers] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_UserPreferences_Users_UserId')
    ALTER TABLE [dbo].[UserPreferences] ADD CONSTRAINT [FK_UserPreferences_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_UserRoles_Roles_RoleCode')
    ALTER TABLE [dbo].[UserRoles] ADD CONSTRAINT [FK_UserRoles_Roles_RoleCode] FOREIGN KEY ([RoleCode]) REFERENCES [dbo].[Roles] ([Code]);
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_UserRoles_Users_UserId')
    ALTER TABLE [dbo].[UserRoles] ADD CONSTRAINT [FK_UserRoles_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([PublicId]);
GO

-- ---------------------------------------------------------------- REFERENCE DATA
-- __EFMigrationsHistory (14 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[__EFMigrationsHistory])
BEGIN
    INSERT INTO [dbo].[__EFMigrationsHistory] ([MigrationId], [ProductVersion]) VALUES
        (N'20261006114440_InitialCreate', N'10.0.12'),
        (N'20261007144259_AddPasswordResetTokens', N'10.0.12'),
        (N'20261007152928_AddEmailVerificationTokens', N'10.0.12'),
        (N'20261007155331_AddUserLockoutEpisode', N'10.0.12'),
        (N'20261007170636_AddRefreshReuseSecurityEvent', N'10.0.12'),
        (N'20261008020553_StoreInvitationStatusAsString', N'10.0.12'),
        (N'20261008033952_AddUserTwoFactorSecret', N'10.0.12'),
        (N'20261008184310_CataloguePhase2', N'10.0.12'),
        (N'20261013175104_RfqProcurement', N'10.0.12'),
        (N'20261014072736_ContentModule', N'10.0.12'),
        (N'20261014102543_AddRegistrationDrafts', N'10.0.12'),
        (N'20261016124119_AddQuotations', N'10.0.12'),
        (N'20261019185834_AddOrdersAndSubscriptions', N'10.0.12'),
        (N'20261127133958_ApparelDomainAlignment', N'10.0.12')
    ;
END
GO

-- Countries (1 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Countries])
BEGIN
    INSERT INTO [dbo].[Countries] ([Code], [Name], [NumericCode]) VALUES
        (N'LK', N'Sri Lanka', N'144')
    ;
END
GO

-- Provinces (9 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Provinces])
BEGIN
    INSERT INTO [dbo].[Provinces] ([Code], [Name]) VALUES
        (N'central', N'Central'),
        (N'eastern', N'Eastern'),
        (N'north-central', N'North Central'),
        (N'northern', N'Northern'),
        (N'north-western', N'North Western'),
        (N'sabaragamuwa', N'Sabaragamuwa'),
        (N'southern', N'Southern'),
        (N'uva', N'Uva'),
        (N'western', N'Western')
    ;
END
GO

-- Districts (25 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Districts])
BEGIN
    INSERT INTO [dbo].[Districts] ([Code], [Name], [ProvinceCode]) VALUES
        (N'ampara', N'Ampara', N'eastern'),
        (N'anuradhapura', N'Anuradhapura', N'north-central'),
        (N'badulla', N'Badulla', N'uva'),
        (N'batticaloa', N'Batticaloa', N'eastern'),
        (N'colombo', N'Colombo', N'western'),
        (N'galle', N'Galle', N'southern'),
        (N'gampaha', N'Gampaha', N'western'),
        (N'hambantota', N'Hambantota', N'southern'),
        (N'jaffna', N'Jaffna', N'northern'),
        (N'kalutara', N'Kalutara', N'western'),
        (N'kandy', N'Kandy', N'central'),
        (N'kegalle', N'Kegalle', N'sabaragamuwa'),
        (N'kilinochchi', N'Kilinochchi', N'northern'),
        (N'kurunegala', N'Kurunegala', N'north-western'),
        (N'mannar', N'Mannar', N'northern'),
        (N'matale', N'Matale', N'central'),
        (N'matara', N'Matara', N'southern'),
        (N'monaragala', N'Monaragala', N'uva'),
        (N'mullaitivu', N'Mullaitivu', N'northern'),
        (N'nuwara-eliya', N'Nuwara Eliya', N'central'),
        (N'polonnaruwa', N'Polonnaruwa', N'north-central'),
        (N'puttalam', N'Puttalam', N'north-western'),
        (N'ratnapura', N'Ratnapura', N'sabaragamuwa'),
        (N'trincomalee', N'Trincomalee', N'eastern'),
        (N'vavuniya', N'Vavuniya', N'northern')
    ;
END
GO

-- Permissions (41 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Permissions])
BEGIN
    INSERT INTO [dbo].[Permissions] ([Code], [Description], [Category]) VALUES
        (N'admin.users.unlock', N'Release a lockout on a platform account (internal administrator)', N'admin'),
        (N'audit.read', N'Read audit logs (internal operator)', N'audit'),
        (N'content.moderate', N'Review or unpublish editorial content', N'content'),
        (N'content.publish', N'Publish editorial content', N'content'),
        (N'order.cancel', N'Cancel an order before fulfilment', N'order'),
        (N'order.create', N'Place an order from an accepted quote', N'order'),
        (N'order.dispute', N'Raise a dispute on an order in progress', N'order'),
        (N'order.fulfill', N'Confirm and fulfil an order (supplier)', N'order'),
        (N'order.read.own', N'Read orders owned by the caller''s organisation', N'order'),
        (N'organization.member.manage', N'Invite, change and remove members of the caller''s organisation', N'organization'),
        (N'product.create', N'Create a product', N'product'),
        (N'product.moderate', N'Approve, reject, or unpublish any product (internal operator)', N'product'),
        (N'product.publish', N'Request publication of a product', N'product'),
        (N'product.update.own', N'Edit or archive the caller''s supplier''s products', N'product'),
        (N'quote.accept', N'Accept a quote', N'quote'),
        (N'quote.decline', N'Decline a quote', N'quote'),
        (N'quote.read.buyer', N'Read quotes against the caller''s organisation''s RFQs', N'quote'),
        (N'quote.read.supplier', N'Read quotes belonging to the caller''s supplier', N'quote'),
        (N'quote.requestRevision', N'Request a quote revision', N'quote'),
        (N'quote.revise', N'Submit a revised quote', N'quote'),
        (N'quote.submit', N'Submit a quote', N'quote'),
        (N'quote.withdraw', N'Withdraw a submitted quote (supplier)', N'quote'),
        (N'review.create', N'Create a supplier review', N'review'),
        (N'review.moderate', N'Approve, hide, or reject reviews', N'review'),
        (N'rfq.award', N'Award an RFQ to a quote', N'rfq'),
        (N'rfq.cancel', N'Cancel an RFQ before award', N'rfq'),
        (N'rfq.close', N'Close an RFQ after award', N'rfq'),
        (N'rfq.create', N'Create a draft RFQ', N'rfq'),
        (N'rfq.match', N'Run RFQ matching and dispatch', N'rfq'),
        (N'rfq.match.decline', N'Decline a matched buying lead', N'rfq'),
        (N'rfq.match.moderate', N'Block or moderate a match (internal operator)', N'rfq'),
        (N'rfq.read.any', N'Read any RFQ across the platform (internal operator)', N'rfq'),
        (N'rfq.read.own', N'Read RFQs owned by the caller''s organisation', N'rfq'),
        (N'rfq.submit', N'Submit a draft RFQ for matching', N'rfq'),
        (N'security.read', N'Read security events (internal operator)', N'security'),
        (N'subscription.bill', N'Bill, invoice, and adjust subscriptions (internal operator)', N'subscription'),
        (N'subscription.manage', N'Manage the caller''s supplier subscription', N'subscription'),
        (N'supplier.read.internal', N'Read supplier records including verification detail (internal operator)', N'supplier'),
        (N'supplier.suspend', N'Suspend or close a supplier (internal operator)', N'supplier'),
        (N'supplier.update.own', N'Edit and submit the caller''s supplier profile', N'supplier'),
        (N'supplier.verify', N'Verify or re-activate a supplier (internal operator)', N'supplier')
    ;
END
GO

-- Roles (10 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Roles])
BEGIN
    INSERT INTO [dbo].[Roles] ([Code], [Name], [Scope]) VALUES
        (N'buyer', N'Buyer', N'Organization'),
        (N'buyerAdmin', N'Buyer administrator', N'Organization'),
        (N'contentEditor', N'Content editor', N'Platform'),
        (N'financeOperator', N'Finance operator', N'Platform'),
        (N'platformAdministrator', N'Platform administrator', N'Platform'),
        (N'procurementOperator', N'Procurement operator', N'Platform'),
        (N'securityAuditor', N'Security auditor', N'Platform'),
        (N'supplierOwner', N'Supplier owner', N'Supplier'),
        (N'supplierUser', N'Supplier user', N'Supplier'),
        (N'verificationOperator', N'Verification operator', N'Platform')
    ;
END
GO

-- RolePermissions (71 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[RolePermissions])
BEGIN
    INSERT INTO [dbo].[RolePermissions] ([RoleCode], [PermissionCode]) VALUES
        (N'platformAdministrator', N'admin.users.unlock'),
        (N'platformAdministrator', N'audit.read'),
        (N'securityAuditor', N'audit.read'),
        (N'contentEditor', N'content.moderate'),
        (N'platformAdministrator', N'content.moderate'),
        (N'contentEditor', N'content.publish'),
        (N'platformAdministrator', N'content.publish'),
        (N'buyerAdmin', N'order.cancel'),
        (N'buyer', N'order.create'),
        (N'buyerAdmin', N'order.create'),
        (N'buyerAdmin', N'order.dispute'),
        (N'supplierOwner', N'order.dispute'),
        (N'supplierOwner', N'order.fulfill'),
        (N'supplierUser', N'order.fulfill'),
        (N'buyer', N'order.read.own'),
        (N'buyerAdmin', N'order.read.own'),
        (N'buyerAdmin', N'organization.member.manage'),
        (N'supplierOwner', N'product.create'),
        (N'supplierUser', N'product.create'),
        (N'platformAdministrator', N'product.moderate'),
        (N'supplierOwner', N'product.publish'),
        (N'supplierOwner', N'product.update.own'),
        (N'supplierUser', N'product.update.own'),
        (N'buyerAdmin', N'quote.accept'),
        (N'buyerAdmin', N'quote.decline'),
        (N'buyer', N'quote.read.buyer'),
        (N'buyerAdmin', N'quote.read.buyer'),
        (N'procurementOperator', N'quote.read.buyer'),
        (N'supplierOwner', N'quote.read.supplier'),
        (N'supplierUser', N'quote.read.supplier'),
        (N'buyerAdmin', N'quote.requestRevision'),
        (N'supplierOwner', N'quote.revise'),
        (N'supplierUser', N'quote.revise'),
        (N'supplierOwner', N'quote.submit'),
        (N'supplierUser', N'quote.submit'),
        (N'supplierOwner', N'quote.withdraw'),
        (N'supplierUser', N'quote.withdraw'),
        (N'buyer', N'review.create'),
        (N'buyerAdmin', N'review.create'),
        (N'contentEditor', N'review.moderate'),
        (N'platformAdministrator', N'review.moderate'),
        (N'buyerAdmin', N'rfq.award'),
        (N'buyer', N'rfq.cancel'),
        (N'buyerAdmin', N'rfq.cancel'),
        (N'buyerAdmin', N'rfq.close'),
        (N'procurementOperator', N'rfq.close'),
        (N'buyer', N'rfq.create'),
        (N'buyerAdmin', N'rfq.create'),
        (N'procurementOperator', N'rfq.match'),
        (N'supplierOwner', N'rfq.match.decline'),
        (N'supplierUser', N'rfq.match.decline'),
        (N'platformAdministrator', N'rfq.match.moderate'),
        (N'procurementOperator', N'rfq.match.moderate'),
        (N'platformAdministrator', N'rfq.read.any'),
        (N'procurementOperator', N'rfq.read.any'),
        (N'buyer', N'rfq.read.own'),
        (N'buyerAdmin', N'rfq.read.own'),
        (N'buyer', N'rfq.submit'),
        (N'buyerAdmin', N'rfq.submit'),
        (N'platformAdministrator', N'security.read'),
        (N'securityAuditor', N'security.read'),
        (N'financeOperator', N'subscription.bill'),
        (N'financeOperator', N'subscription.manage'),
        (N'supplierOwner', N'subscription.manage'),
        (N'platformAdministrator', N'supplier.read.internal'),
        (N'verificationOperator', N'supplier.read.internal'),
        (N'platformAdministrator', N'supplier.suspend'),
        (N'verificationOperator', N'supplier.suspend'),
        (N'supplierOwner', N'supplier.update.own'),
        (N'platformAdministrator', N'supplier.verify'),
        (N'verificationOperator', N'supplier.verify')
    ;
END
GO

-- UnitOfMeasures (17 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[UnitOfMeasures])
BEGIN
    INSERT INTO [dbo].[UnitOfMeasures] ([PublicId], [Code], [Name], [PluralName], [DimensionKind]) VALUES
        ('01a21d3f-e53f-7e05-a3c4-13798cbcf91a', N'dozen', N'Dozen', N'Dozens', N'Count'),
        ('01a21d3f-e540-78ab-9479-186931a154d1', N'roll', N'Roll', N'Rolls', N'Count'),
        ('01a21d3f-e53f-7e60-919a-30a646b63590', N'hour', N'Hour', N'Hours', N'Time'),
        ('01a21d3f-e53f-7da8-9175-5b5bcd74cab0', N'm', N'Metre', N'Metres', N'Length'),
        ('01a21d3f-e53f-7224-ab60-65722f37e63d', N'pack', N'Pack', N'Packs', N'Count'),
        ('01a21d3f-e53f-7a7c-87ea-66bf68b1fc3f', N'cone', N'Cone', N'Cones', N'Count'),
        ('01a21d3f-e540-7824-8aab-6cdc4fa271cd', N'sqm', N'Square Metre', N'Square Metres', N'Area'),
        ('01a21d3f-e53e-783f-b526-6d9c0f956e2e', N'kg', N'Kilogram', N'Kilograms', N'Mass'),
        ('01a21d3f-e53f-7e7d-a108-7eab8cd9acda', N'set', N'Set', N'Sets', N'Count'),
        ('01a21d3f-e53f-77af-8512-8b999a5c07ca', N'gross', N'Gross', N'Gross', N'Count'),
        ('01a21d3f-e53f-7e72-88bf-93ed945f30fd', N'style', N'Style', N'Styles', N'Count'),
        ('01a21d3f-e53f-7a97-8ec9-9e12cac610da', N'month', N'Month', N'Months', N'Time'),
        ('01a21d3f-e53f-718a-a330-baa8bf5728b5', N'project', N'Project', N'Projects', N'Count'),
        ('01a21d3f-e540-7236-b549-c335090fc3a2', N'yd', N'Yard', N'Yards', N'Length'),
        ('01a21d3f-e53f-7fd7-836c-c76ab1dc123a', N'lot', N'Lot', N'Lots', N'Count'),
        ('01a21d3f-e53f-7dfe-87ee-f2fc9ff3e6e7', N'each', N'Each', N'Each', N'Count'),
        ('01a21d3f-e53f-7d81-a2ee-ffbb9b2f1992', N'day', N'Day', N'Days', N'Time')
    ;
END
GO

-- StateTransitions (84 rows)
IF NOT EXISTS (SELECT 1 FROM [dbo].[StateTransitions])
BEGIN
    INSERT INTO [dbo].[StateTransitions] ([Entity], [FromState], [ToState], [PermissionCode], [RequiresReason], [IsForbidden], [Notes]) VALUES
        (N'Product', N'Draft', N'Archived', N'product.update.own', 0, 0, NULL),
        (N'Product', N'Draft', N'PendingReview', N'product.publish', 0, 0, N'supplier submits for review'),
        (N'Product', N'Draft', N'Rejected', N'product.moderate', 1, 0, N'notify supplier'),
        (N'Product', N'PendingReview', N'Published', N'product.moderate', 0, 0, NULL),
        (N'Product', N'PendingReview', N'Rejected', N'product.moderate', 1, 0, N'notify supplier'),
        (N'Product', N'Published', N'Unpublished', N'product.update.own', 0, 0, NULL),
        (N'Product', N'Rejected', N'Archived', N'product.update.own', 0, 0, NULL),
        (N'Product', N'Unpublished', N'Archived', N'product.update.own', 0, 0, NULL),
        (N'Product', N'Unpublished', N'Published', N'product.publish', 0, 0, NULL),
        (N'PurchaseOrder', N'Confirmed', N'Cancelled', N'order.cancel', 1, 0, NULL),
        (N'PurchaseOrder', N'Confirmed', N'Disputed', N'order.dispute', 1, 0, NULL),
        (N'PurchaseOrder', N'Confirmed', N'SupplierAcknowledged', N'order.fulfill', 0, 0, NULL),
        (N'PurchaseOrder', N'Draft', N'Cancelled', N'order.cancel', 1, 0, NULL),
        (N'PurchaseOrder', N'Draft', N'Confirmed', N'order.create', 0, 0, NULL),
        (N'PurchaseOrder', N'PartiallyFulfilled', N'Cancelled', N'order.cancel', 1, 0, NULL),
        (N'PurchaseOrder', N'PartiallyFulfilled', N'Fulfilled', N'order.fulfill', 0, 0, NULL),
        (N'PurchaseOrder', N'Processing', N'Cancelled', N'order.cancel', 1, 0, NULL),
        (N'PurchaseOrder', N'Processing', N'Disputed', N'order.dispute', 1, 0, NULL),
        (N'PurchaseOrder', N'Processing', N'PartiallyFulfilled', N'order.fulfill', 0, 0, NULL),
        (N'PurchaseOrder', N'SupplierAcknowledged', N'Cancelled', N'order.cancel', 1, 0, NULL),
        (N'PurchaseOrder', N'SupplierAcknowledged', N'Disputed', N'order.dispute', 1, 0, NULL),
        (N'PurchaseOrder', N'SupplierAcknowledged', N'Processing', N'order.fulfill', 0, 0, NULL),
        (N'Quote', N'Draft', N'Submitted', N'quote.submit', 0, 0, NULL),
        (N'Quote', N'Expired', N'Accepted', N'quote.accept', 0, 1, N'accepting an expired quote is rejected (§64)'),
        (N'Quote', N'Revised', N'Accepted', N'quote.accept', 0, 0, NULL),
        (N'Quote', N'Revised', N'Expired', NULL, 0, 0, N'system (ValidUntil passed)'),
        (N'Quote', N'Revised', N'Rejected', N'quote.decline', 0, 0, NULL),
        (N'Quote', N'Revised', N'RevisionRequested', N'quote.requestRevision', 1, 0, N'buyer asks again after a revision'),
        (N'Quote', N'Revised', N'Withdrawn', N'quote.withdraw', 0, 0, NULL),
        (N'Quote', N'RevisionRequested', N'Revised', N'quote.revise', 0, 0, NULL),
        (N'Quote', N'Submitted', N'Accepted', N'quote.accept', 0, 0, NULL),
        (N'Quote', N'Submitted', N'Expired', NULL, 0, 0, N'system (ValidUntil passed)'),
        (N'Quote', N'Submitted', N'Rejected', N'quote.decline', 0, 0, NULL),
        (N'Quote', N'Submitted', N'RevisionRequested', N'quote.requestRevision', 1, 0, NULL),
        (N'Quote', N'Submitted', N'UnderReview', N'quote.read.buyer', 0, 0, N'system'),
        (N'Quote', N'Submitted', N'Withdrawn', N'quote.withdraw', 0, 0, NULL),
        (N'Quote', N'UnderReview', N'Accepted', N'quote.accept', 0, 0, NULL),
        (N'Quote', N'UnderReview', N'Expired', NULL, 0, 0, N'system (ValidUntil passed)'),
        (N'Quote', N'UnderReview', N'Rejected', N'quote.decline', 0, 0, NULL),
        (N'Quote', N'UnderReview', N'RevisionRequested', N'quote.requestRevision', 1, 0, NULL),
        (N'Quote', N'UnderReview', N'Withdrawn', N'quote.withdraw', 0, 0, NULL),
        (N'RFQ', N'Awarded', N'Closed', N'rfq.close', 0, 0, NULL),
        (N'RFQ', N'Awarded', N'Ordered', N'order.create', 0, 0, N'system'),
        (N'RFQ', N'Dispatched', N'ReceivingQuotes', N'rfq.match', 0, 0, N'system'),
        (N'RFQ', N'Draft', N'Cancelled', N'rfq.cancel', 1, 0, NULL),
        (N'RFQ', N'Draft', N'Submitted', N'rfq.submit', 0, 0, NULL),
        (N'RFQ', N'Matching', N'Dispatched', N'rfq.match', 0, 0, N'system'),
        (N'RFQ', N'Negotiating', N'Awarded', N'rfq.award', 0, 0, NULL),
        (N'RFQ', N'Negotiating', N'Cancelled', N'rfq.cancel', 1, 0, NULL),
        (N'RFQ', N'Negotiating', N'Closed', N'rfq.close', 0, 0, NULL),
        (N'RFQ', N'Negotiating', N'Expired', NULL, 0, 0, N'system (scheduler)'),
        (N'RFQ', N'ReceivingQuotes', N'Awarded', N'rfq.award', 0, 0, NULL),
        (N'RFQ', N'ReceivingQuotes', N'Cancelled', N'rfq.cancel', 1, 0, NULL),
        (N'RFQ', N'ReceivingQuotes', N'Closed', N'rfq.close', 0, 0, NULL),
        (N'RFQ', N'ReceivingQuotes', N'Expired', NULL, 0, 0, N'system (scheduler)'),
        (N'RFQ', N'ReceivingQuotes', N'Negotiating', N'quote.accept', 0, 0, N'system'),
        (N'RFQ', N'Submitted', N'Cancelled', N'rfq.cancel', 1, 0, NULL),
        (N'RFQ', N'Submitted', N'Matching', N'rfq.match', 0, 0, N'system'),
        (N'RFQMatch', N'*', N'Declined', N'rfq.match.decline', 1, 0, N'any → Declined (reason required)'),
        (N'RFQMatch', N'Matched', N'Blocked', N'rfq.match.moderate', 1, 0, N'admin'),
        (N'RFQMatch', N'Matched', N'Expired', NULL, 0, 0, N'system'),
        (N'RFQMatch', N'Matched', N'Notified', NULL, 0, 0, N'system'),
        (N'RFQMatch', N'Notified', N'Blocked', N'rfq.match.moderate', 1, 0, N'admin'),
        (N'RFQMatch', N'Notified', N'Expired', NULL, 0, 0, N'system'),
        (N'RFQMatch', N'Notified', N'Viewed', NULL, 0, 0, N'system'),
        (N'RFQMatch', N'Viewed', N'Blocked', N'rfq.match.moderate', 1, 0, N'admin'),
        (N'RFQMatch', N'Viewed', N'Quoting', NULL, 0, 0, N'system'),
        (N'Subscription', N'Active', N'Cancelled', N'subscription.manage', 0, 0, NULL),
        (N'Subscription', N'Active', N'PastDue', NULL, 0, 0, N'system (billing sweep)'),
        (N'Subscription', N'Expired', N'Active', NULL, 0, 0, N'system (renewal)'),
        (N'Subscription', N'GracePeriod', N'Cancelled', N'subscription.manage', 0, 0, NULL),
        (N'Subscription', N'GracePeriod', N'Expired', NULL, 0, 0, N'system'),
        (N'Subscription', N'GracePeriod', N'Suspended', NULL, 0, 0, N'system (billing sweep)'),
        (N'Subscription', N'PastDue', N'Cancelled', N'subscription.manage', 0, 0, NULL),
        (N'Subscription', N'PastDue', N'GracePeriod', NULL, 0, 0, N'system (billing sweep)'),
        (N'Subscription', N'Suspended', N'Expired', NULL, 0, 0, N'system'),
        (N'Subscription', N'Trial', N'Active', NULL, 0, 0, N'system (payment)'),
        (N'Subscription', N'Trial', N'Cancelled', N'subscription.manage', 0, 0, N'supplier abandons before the first payment'),
        (N'Supplier', N'Active', N'Closed', N'supplier.suspend', 1, 0, NULL),
        (N'Supplier', N'Active', N'Suspended', N'supplier.suspend', 1, 0, NULL),
        (N'Supplier', N'Draft', N'PendingVerification', N'supplier.update.own', 0, 0, N'supplier submits profile'),
        (N'Supplier', N'PendingVerification', N'Active', N'supplier.verify', 0, 0, NULL),
        (N'Supplier', N'Suspended', N'Active', N'supplier.verify', 0, 0, NULL),
        (N'Supplier', N'Suspended', N'Closed', N'supplier.suspend', 1, 0, NULL)
    ;
END
GO

