param(
    [Parameter(Mandatory)]
    [string]$Server,

    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$Database,

    [Parameter(Mandatory)]
    [string]$BackupPath,

    [switch]$ReplaceExisting,
    [switch]$ConfirmProduction
)

$ErrorActionPreference = 'Stop'
if ($Database -eq 'GURPS' -and -not $ConfirmProduction) {
    throw 'Restoring the production database requires -ConfirmProduction.'
}

$sqlcmdCommand = Get-Command sqlcmd -ErrorAction Stop
$backupPath = [IO.Path]::GetFullPath((Resolve-Path $BackupPath).Path)
$escapedPath = $backupPath.Replace("'", "''")
$existsQuery = "SELECT CASE WHEN DB_ID(N'$Database') IS NULL THEN 0 ELSE 1 END;"
$existsOutput = & $sqlcmdCommand.Source -S $Server -E -b -h -1 -W -Q $existsQuery
if ($LASTEXITCODE -ne 0) {
    throw 'Could not inspect the target database.'
}
$databaseExists = [int](($existsOutput | Select-Object -First 1).Trim()) -eq 1
if ($databaseExists -and -not $ReplaceExisting) {
    throw 'The target database already exists. Pass -ReplaceExisting to authorize overwriting it.'
}

$verifyQuery = "RESTORE VERIFYONLY FROM DISK = N'$escapedPath' WITH CHECKSUM;"
& $sqlcmdCommand.Source -S $Server -E -b -Q $verifyQuery
if ($LASTEXITCODE -ne 0) {
    throw 'Backup verification failed; restore was not started.'
}

$restoreQuery = @"
IF DB_ID(N'$Database') IS NOT NULL
    ALTER DATABASE [$Database] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
BEGIN TRY
    RESTORE DATABASE [$Database] FROM DISK = N'$escapedPath' WITH REPLACE, CHECKSUM, STATS = 10;
    ALTER DATABASE [$Database] SET MULTI_USER;
END TRY
BEGIN CATCH
    IF DB_ID(N'$Database') IS NOT NULL
        ALTER DATABASE [$Database] SET MULTI_USER;
    THROW;
END CATCH;
"@
& $sqlcmdCommand.Source -S $Server -E -b -Q $restoreQuery
if ($LASTEXITCODE -ne 0) {
    throw "Restore failed for '$Database'."
}