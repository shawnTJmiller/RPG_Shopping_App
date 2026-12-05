param(
    [Parameter(Mandatory)]
    [string]$Server,

    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$Database,

    [Parameter(Mandatory)]
    [ValidateSet('Development', 'Staging', 'Production')]
    [string]$Environment,

    [string]$BackupDirectory,
    [switch]$ConfirmProduction,
    [switch]$AdoptExistingSchema
)

$ErrorActionPreference = 'Stop'

if ($Environment -eq 'Production' -and -not $ConfirmProduction) {
    throw 'Production deployment requires -ConfirmProduction.'
}

$sqlcmdCommand = Get-Command sqlcmd -ErrorAction Stop
$sqlcmdPath = $sqlcmdCommand.Source
$databaseArgument = "[$Database]"

function Invoke-SqlCommand {
    param([string[]]$Arguments)

    & $sqlcmdPath @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "sqlcmd failed with exit code $LASTEXITCODE."
    }
}

function Get-SqlScalar {
    param([string]$Query)

    $result = & $sqlcmdPath -S $Server -E -d $Database -b -h -1 -W -Q "SET NOCOUNT ON; $Query" 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ($result -join [Environment]::NewLine)
    }

    return ($result | ForEach-Object { $_.ToString().Trim() } | Where-Object { $_ } | Select-Object -First 1)
}

$bootstrapScript = Join-Path $PSScriptRoot 'Bootstrap-MigrationHistory.sql'
Invoke-SqlCommand @('-S', $Server, '-E', '-d', $Database, '-b', '-i', $bootstrapScript)

$migrationRoot = Join-Path (Split-Path $PSScriptRoot -Parent) 'Migrations'
$migrations = Get-ChildItem -Path $migrationRoot -Filter 'V*.sql' -File | Sort-Object Name
$adoptionChecks = @{
    'V001__Initial_Domain_Schemas' = @(
        "OBJECT_ID(N'[Equipment].[Items]', N'U')",
        "OBJECT_ID(N'[Equipment].[WeaponAttackModes]', N'U')",
        "OBJECT_ID(N'[Shopping].[MerchantInventory]', N'U')",
        "OBJECT_ID(N'[Reference].[DamageTypes]', N'U')"
    )
    'V002__Reference_Definitions_And_Vehicle_Detail' = @(
        "OBJECT_ID(N'[Reference].[Advantages]', N'U')",
        "OBJECT_ID(N'[Reference].[Techniques]', N'U')",
        "OBJECT_ID(N'[Equipment].[VehicleLocations]', N'U')",
        "OBJECT_ID(N'[Equipment].[VehicleWeapons]', N'U')"
    )
    'V003__Equipment_Variants_And_Modifier_Effects' = @(
        "OBJECT_ID(N'[Equipment].[ItemVariants]', N'U')",
        "OBJECT_ID(N'[Equipment].[ModifierEffects]', N'U')",
        "OBJECT_ID(N'[Equipment].[ItemVariantModifierAssignments]', N'U')",
        "OBJECT_ID(N'[Shopping].[MerchantPriceModifierAssignments]', N'U')"
    )
}

foreach ($migration in $migrations) {
    $migrationId = [IO.Path]::GetFileNameWithoutExtension($migration.Name)
    $checksum = (Get-FileHash -Path $migration.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $escapedMigrationId = $migrationId.Replace("'", "''")
    $appliedChecksum = Get-SqlScalar "SELECT Checksum FROM dbo.SchemaMigrations WHERE MigrationID = N'$escapedMigrationId';"

    if ($appliedChecksum) {
        if ($appliedChecksum.ToLowerInvariant() -ne $checksum) {
            throw "Applied migration '$migrationId' has a checksum mismatch. Applied migrations must not be edited."
        }

        Write-Host "Already applied: $migrationId"
        continue
    }

    if ($AdoptExistingSchema -and $adoptionChecks.ContainsKey($migrationId)) {
        $expectedCount = $adoptionChecks[$migrationId].Count
        $objectValues = ($adoptionChecks[$migrationId] | ForEach-Object { "($_)" }) -join ', '
        $foundCount = [int](Get-SqlScalar "SELECT COUNT(*) FROM (VALUES $objectValues) AS required(ObjectId) WHERE required.ObjectId IS NOT NULL;")
        if ($foundCount -eq $expectedCount) {
            Invoke-SqlCommand @(
                '-S', $Server, '-E', '-d', $Database, '-b', '-Q',
                "INSERT dbo.SchemaMigrations (MigrationID, Checksum, AdoptedExisting) VALUES (N'$escapedMigrationId', '$checksum', 1);"
            )
            Write-Host "Registered existing schema: $migrationId"
            continue
        }
    }

    if ($Environment -eq 'Production') {
        $backupScript = Join-Path $PSScriptRoot 'Backup-Database.ps1'
        $backupArguments = @{
            Server = $Server
            Database = $Database
            BackupLabel = $migrationId
        }
        if ($BackupDirectory) {
            $backupArguments.BackupDirectory = $BackupDirectory
        }
        & $backupScript @backupArguments
        if ($LASTEXITCODE -ne 0) {
            throw "Backup failed; production migration '$migrationId' was not run."
        }
    }

    Write-Host "Applying: $migrationId"
    Invoke-SqlCommand @('-S', $Server, '-E', '-d', $Database, '-b', '-i', $migration.FullName)
    Invoke-SqlCommand @(
        '-S', $Server, '-E', '-d', $Database, '-b', '-Q',
        "INSERT dbo.SchemaMigrations (MigrationID, Checksum) VALUES (N'$escapedMigrationId', '$checksum');"
    )
}