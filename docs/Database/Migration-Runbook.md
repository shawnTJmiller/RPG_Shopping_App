# Migration Runbook

## Environment Targets

| Application environment | Local database |
| --- | --- |
| Development | `GURPS_Dev` |
| Staging | `GURPS_Staging` |
| Production | `GURPS` |

The application selects an environment with `GURPS_ENVIRONMENT`; connection details come from `GURPS_SQL_SERVER_<ENV>`, `GURPS_SQL_DATABASE_<ENV>`, and `GURPS_SQL_AUTHENTICATION_<ENV>`. Generic `GURPS_SQL_SERVER`, `GURPS_SQL_DATABASE`, and `GURPS_SQL_AUTHENTICATION` values are fallback settings. Application code contains no environment database name.

## Apply Changes

Run from the repository root with Windows Authentication and `sqlcmd` available:

```powershell
.\database\Deployment\Initialize-LocalDatabases.ps1 -Environment Development
.\database\Deployment\Initialize-LocalDatabases.ps1 -Environment Staging
```

The initializer creates a target only if it does not exist. To initialize all three local targets, including production, use `-Environment All -ConfirmProduction -BackupDirectory <path>`. Production migrations require a verified backup before each unapplied migration. Create the backup directory outside the repository and grant the SQL Server service account write access to it.

After schema deployment, run `database/Deployment/Configure-ApplicationRole.sql` as a database administrator and add the intended Windows or Entra database principal to `GurpsAppRuntime`. Do not run the application as `sa` or `dbo`. The role grants read access to reference/equipment/shopping, insert access across the Reference, Equipment, Shopping, Characters, Creatures, and World schemas for the table-entry menu, and update access to shopping inventory.

For application connections, configure SQL Server with a client-trusted certificate whose subject alternative name matches the configured `GURPS_SQL_SERVER_<ENV>` value. `sqlcmd -E` validation does not prove that the .NET client trusts the SQL certificate; the app correctly rejects an untrusted certificate.

To deploy one existing database directly, call `Deploy-Database.ps1` with an explicit `-Environment`; production also requires `-ConfirmProduction`. Do not point automated tests or feature branches at production.

## Migration Rules

- Migration filenames are ordered `V###__Description.sql`.
- `dbo.SchemaMigrations` records the migration name, SHA-256 checksum, application time, and whether an existing schema was explicitly adopted.
- Existing migration checksums must match exactly. Add a new migration instead of editing an applied one.
- `-AdoptExistingSchema` only registers migrations whose required signature tables already exist; it does not run or alter DDL. Review the target schema before using it.
- A migration that fails uses `XACT_ABORT` and an explicit transaction. Investigate the SQL error before retrying.

## Validation

Run the unit tests and database metadata validation against development or staging. Production validation is read-only and requires `-ConfirmProduction`:

```powershell
dotnet test .\GurpsShoppingApp.Tests\GurpsShoppingApp.Tests.csproj
.\database\Deployment\Test-DatabaseSchema.ps1 -Server localhost -Database GURPS_Dev
.\database\Deployment\Test-DatabaseSchema.ps1 -Server localhost -Database GURPS -ConfirmProduction
```

Automated CI validates .NET build/tests, parses deployment scripts, and applies both migrations to an isolated SQL Server container. It does not connect to local staging or production.