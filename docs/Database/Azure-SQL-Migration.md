# Future Azure SQL Migration Readiness

No cloud resources are provisioned by this repository, and the application currently targets local SQL Server through configuration. The migration path is designed to avoid cross-database queries, linked servers, SQL Server Agent dependencies, local file paths in application logic, and SQL syntax incompatible with Azure SQL Database.

## Migration Outline

1. Assess the exact local SQL Server version, database compatibility level, schema, collations, constraints, and data types with Microsoft Data Migration Assistant or the current Azure migration tooling.
2. Provision Azure SQL Database and networking separately, with private access where practical. Do not expose the local SQL Server to the public internet.
3. Apply the same versioned schema migrations to an empty Azure database after compatibility validation.
4. Migrate verified reference data and user data using an approved offline or online migration path. Validate row counts, relationships, and application query results before cutover.
5. Configure a Microsoft Entra administrator, create a least-privileged database principal, and assign managed identity or a developer's approved Entra identity.
6. Set `GURPS_ENVIRONMENT` and the target-specific `GURPS_SQL_SERVER_<ENV>`, `GURPS_SQL_DATABASE_<ENV>`, and `GURPS_SQL_AUTHENTICATION_<ENV>` values. Use `ActiveDirectoryDefault` for supported developer/CI identity flows and `ActiveDirectoryManagedIdentity` for an Azure host with managed identity enabled.
7. Require TLS encryption and server-certificate validation. The Data connection builder fixes `Encrypt=True` and `TrustServerCertificate=False` for all modes.
8. Run unit tests, migration checks, schema validation, and read-only application smoke tests; compare backups and recovery objectives before production cutover.

## Known Follow-up

The migration scripts have been exercised against a local SQL Server instance, not Azure SQL Database. Validate every migration against the Azure SQL compatibility target before migration. No source-book equipment rows, legacy data export, Azure resources, identity assignments, or network rules are included here.