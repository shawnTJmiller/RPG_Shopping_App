IF DATABASE_PRINCIPAL_ID(N'GurpsAppRuntime') IS NULL
    CREATE ROLE [GurpsAppRuntime] AUTHORIZATION [dbo];

GRANT SELECT ON SCHEMA::[Reference] TO [GurpsAppRuntime];
GRANT SELECT ON SCHEMA::[Equipment] TO [GurpsAppRuntime];
GRANT SELECT ON SCHEMA::[Shopping] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[Reference] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[Equipment] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[Shopping] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[Characters] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[Creatures] TO [GurpsAppRuntime];
GRANT INSERT ON SCHEMA::[World] TO [GurpsAppRuntime];
GRANT UPDATE ON OBJECT::[Shopping].[MerchantInventory] TO [GurpsAppRuntime];