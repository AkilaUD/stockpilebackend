-- 07-pricing-entitlements.sql
-- Adds the plan-card features from the ApparelDotz plan sheet to the hosted plans.
-- Idempotent: a row is inserted only when that plan does not already carry the key.
-- The seeder never edits existing plans, so this script is the only path to the
-- hosted database for these rows.

SET NOCOUNT ON;

DECLARE @rows TABLE (
    Code           nvarchar(40)  NOT NULL,
    EntitlementKey nvarchar(40)  NOT NULL,
    LimitValue     int           NULL,
    IsUnlimited    bit           NOT NULL,
    TextValue      nvarchar(100) NULL,
    DisplayOrder   int           NOT NULL
);

INSERT INTO @rows (Code, EntitlementKey, LimitValue, IsUnlimited, TextValue, DisplayOrder) VALUES
    -- Starter
    (N'starter',    N'directCalls',      100,  0, NULL,         5),
    (N'starter',    N'productUploads',     5,  0, NULL,         6),
    (N'starter',    N'supportHours',    NULL,  0, N'Mon-Fri',   7),
    (N'starter',    N'transactionFees', NULL,  0, N'none',      8),
    -- Standard
    (N'standard',   N'directCalls',      200,  0, NULL,         7),
    (N'standard',   N'productUploads',     5,  0, NULL,         8),
    (N'standard',   N'socialAds',       NULL,  0, N'basic',     9),
    (N'standard',   N'googleAds',       NULL,  0, N'standard', 10),
    (N'standard',   N'detailedReports', NULL,  0, NULL,        11),
    (N'standard',   N'supportHours',    NULL,  0, N'Mon-Fri',  12),
    (N'standard',   N'transactionFees', NULL,  0, N'none',     13),
    -- Enterprise
    (N'enterprise', N'directCalls',      NULL,  1, NULL,         8),
    (N'enterprise', N'productUploads',     10,  0, NULL,         9),
    (N'enterprise', N'socialAds',        NULL,  0, N'advanced', 10),
    (N'enterprise', N'googleAds',        NULL,  0, N'advanced', 11),
    (N'enterprise', N'detailedReports',  NULL,  0, NULL,        12),
    (N'enterprise', N'whatsappNotifications', NULL, 0, NULL,    13),
    (N'enterprise', N'supportHours',     NULL,  0, N'Mon-Fri',  14),
    (N'enterprise', N'transactionFees',  NULL,  0, N'none',     15);

INSERT INTO dbo.SubscriptionEntitlements (PlanId, EntitlementKey, LimitValue, IsUnlimited, TextValue, DisplayOrder)
SELECT p.PublicId, r.EntitlementKey, r.LimitValue, r.IsUnlimited, r.TextValue, r.DisplayOrder
FROM @rows AS r
JOIN dbo.SubscriptionPlans AS p ON p.Code = r.Code
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.SubscriptionEntitlements AS e
    WHERE e.PlanId = p.PublicId AND e.EntitlementKey = r.EntitlementKey
);

SELECT @@ROWCOUNT AS InsertedRows;
