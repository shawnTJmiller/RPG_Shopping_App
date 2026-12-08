# GURPS Shopping App

A .NET 11 console application and modular foundation for a GURPS toolkit. Shopping remains the first domain; reusable GURPS definitions and equipment are separated from merchant pricing and inventory.

## Projects

- `GurpsShoppingApp.csproj`: existing console application and composition root.
- `src/GurpsShoppingApp.Core`: provider-independent domain records and repository contracts.
- `src/GurpsShoppingApp.Data`: SQL Server connection configuration and parameterized repositories.
- `GurpsShoppingApp.Tests`: focused unit tests for database configuration and table input validation.
- `database`: SQL Server-compatible schemas, ordered migrations, deployment and recovery scripts.

When database settings are present, BUY browses equipment categories and items through the SQL catalog repository. ADD ITEMS TO LIST browses visible database schemas and tables and inserts one parameterized row at a time; generated columns are skipped, blank input becomes `NULL`, and integer and bit values are validated. `Configure-ApplicationRole.sql` grants the runtime role `INSERT` permission across the application schemas; rerun it on existing databases to apply the grants. UPLOAD FILE, SELL, and TRADE remain placeholders; purchase/transaction behavior awaits explicit interaction requirements and verified source data. Without database settings, the menu remains usable offline.

## Local Development

Prerequisites: .NET 11 SDK, a local SQL Server instance, `sqlcmd`, and Windows credentials with permission to create databases. Local connections use Windows Authentication, encryption, and certificate validation. Configure SQL Server with a certificate whose identity matches the configured server name and whose issuer is trusted by the client. The current local instance presents an untrusted certificate chain, so the app will reject its connection until that is corrected. Do not disable certificate validation to work around local TLS setup.

Configure the application process for one environment. Specific environment values take precedence over generic values:

```powershell
$env:GURPS_ENVIRONMENT = "Development"
$env:GURPS_SQL_SERVER_DEVELOPMENT = "localhost"
$env:GURPS_SQL_DATABASE_DEVELOPMENT = "GURPS_Dev"
$env:GURPS_SQL_AUTHENTICATION_DEVELOPMENT = "Windows"
```

Alternatively, `appsettings.json` and `appsettings.<Environment>.json` can contain a `Gurps:Database` section with `Server`, `Database`, and `Authentication` values. `appsettings.Local.json` is loaded as a local override and is ignored by Git. Environment variables override JSON settings. Do not put credentials in any JSON file; use Windows or Entra passwordless authentication and have the hosting environment inject configuration.

Accepted `GURPS_ENVIRONMENT` values are `Development`, `Staging`, and `Production`. Authentication modes are `Windows`, `ActiveDirectoryDefault`, and `ActiveDirectoryManagedIdentity`. Credentials and connection strings should not be committed.

Initialize or advance one local environment without dropping or replacing an existing database:

```powershell
.\database\Deployment\Initialize-LocalDatabases.ps1 -Environment Development
.\database\Deployment\Initialize-LocalDatabases.ps1 -Environment Staging
```

Production requires an explicit confirmation and a working backup destination. Set `GURPS_BACKUP_DIRECTORY` or pass `-BackupDirectory`; otherwise the script asks SQL Server for its configured backup path:

```powershell
.\database\Deployment\Initialize-LocalDatabases.ps1 -Environment Production -ConfirmProduction -BackupDirectory "D:\GurpsSqlBackups"
```

`-Environment All` creates missing targets only. It also requires `-ConfirmProduction`; production migrations take a verified backup first. Existing databases are never dropped by initialization. The development schema used during implementation was validated and registered in migration history using the adoption path; no data was seeded.

Run the app and checks:

```powershell
dotnet run --project .\GurpsShoppingApp.csproj
dotnet test .\GurpsShoppingApp.Tests\GurpsShoppingApp.Tests.csproj
```

## Database Layout

The initial migrations create `Reference`, `Equipment`, `Shopping`, `Characters`, `Creatures`, and `World` schemas in each environment database. Reference, Equipment, and Shopping have initial normalized tables and cross-schema foreign keys. Characters, Creatures, and World are schema placeholders only; their tables are deferred until requirements define their relationships and constraints.

See [database architecture](docs/Architecture/Database-Architecture.md), [migration runbook](docs/Database/Migration-Runbook.md), [backup and recovery](docs/Database/Backup-Recovery.md), and [Azure SQL readiness](docs/Database/Azure-SQL-Migration.md).

## Source Data Status

No Basic Set source files, licensed data exports, existing populated database, or verified equipment records were present in the workspace. The schema preserves original display expressions, conditional statistics, modifiers, source references, and notes, but official equipment and reference rows have intentionally not been fabricated or seeded. The [coverage matrix](docs/Database/Equipment-Data-Coverage.csv) marks source review as blocked pending lawful source material.
