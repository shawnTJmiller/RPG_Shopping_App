param(
    [Parameter(Mandatory)]
    [string]$Server,

    [Parameter(Mandatory)]
    [ValidateSet('GURPS_Dev', 'GURPS_Staging', 'GURPS')]
    [string]$Database,

    [switch]$ConfirmProduction
)

$ErrorActionPreference = 'Stop'
if ($Database -eq 'GURPS' -and -not $ConfirmProduction) {
    throw 'Production schema validation requires -ConfirmProduction.'
}

$sqlcmdCommand = Get-Command sqlcmd -ErrorAction Stop
$query = @'
SET NOCOUNT ON;
IF (SELECT COUNT(*) FROM sys.schemas WHERE name IN (N'Reference', N'Equipment', N'Shopping', N'Characters', N'Creatures', N'World')) <> 6
    THROW 51000, 'One or more required domain schemas are missing.', 1;
IF EXISTS
(
    SELECT 1
    FROM sys.tables AS t
    LEFT JOIN sys.key_constraints AS pk ON pk.parent_object_id = t.object_id AND pk.type = N'PK'
    WHERE t.is_ms_shipped = 0 AND pk.object_id IS NULL
)
    THROW 51001, 'A user table has no primary key.', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1)
    THROW 51002, 'A foreign key is disabled or untrusted.', 1;
IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.tables AS parentTable ON parentTable.object_id = fk.parent_object_id
    INNER JOIN sys.schemas AS parentSchema ON parentSchema.schema_id = parentTable.schema_id
    INNER JOIN sys.tables AS referencedTable ON referencedTable.object_id = fk.referenced_object_id
    INNER JOIN sys.schemas AS referencedSchema ON referencedSchema.schema_id = referencedTable.schema_id
    WHERE parentSchema.name = N'Shopping' AND parentTable.name = N'MerchantInventory'
      AND referencedSchema.name = N'Equipment' AND referencedTable.name = N'Items'
)
    THROW 51003, 'The merchant inventory to equipment relationship is missing.', 1;
IF (SELECT COUNT(*) FROM dbo.SchemaMigrations WHERE MigrationID IN
    (N'V001__Initial_Domain_Schemas', N'V002__Reference_Definitions_And_Vehicle_Detail',
     N'V003__Equipment_Variants_And_Modifier_Effects')) <> 3
    THROW 51004, 'Expected schema migrations are not recorded.', 1;
IF OBJECT_ID(N'Equipment.ItemVariantModifierAssignments', N'U') IS NULL
    THROW 51005, 'Instance-level modifier assignment table is missing.', 1;
PRINT N'PASS: schemas, primary keys, trusted foreign keys, cross-schema relationship, and migration history validated.';
'@

& $sqlcmdCommand.Source -S $Server -E -d $Database -b -Q $query
if ($LASTEXITCODE -ne 0) {
    throw "Schema validation failed for '$Database'."
}