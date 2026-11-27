BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261127154939_AddUserGoogleSubject'
)
BEGIN
    ALTER TABLE [Users] ADD [GoogleSubject] nvarchar(255) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261127154939_AddUserGoogleSubject'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_Users_GoogleSubject] ON [Users] ([GoogleSubject]) WHERE [GoogleSubject] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261127154939_AddUserGoogleSubject'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261127154939_AddUserGoogleSubject', N'10.0.12');
END;

COMMIT;
GO

