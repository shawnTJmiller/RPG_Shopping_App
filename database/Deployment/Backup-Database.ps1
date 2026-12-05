param(
    [Parameter(Mandatory)]
    [string]$Server,

    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9_]+$')]
    [string]$Database,

    [string]$BackupDirectory,

    [ValidatePattern('^[A-Za-z0-9_-]+$')]
    [string]$BackupLabel
)

$ErrorActionPreference = 'Stop'
$sqlcmdCommand = Get-Command sqlcmd -ErrorAction Stop
if ([string]::IsNullOrWhiteSpace($BackupDirectory)) {
    $BackupDirectory = $env:GURPS_BACKUP_DIRECTORY
}
if ([string]::IsNullOrWhiteSpace($BackupDirectory)) {
    $defaultBackupPath = & $sqlcmdCommand.Source -S $Server -E -b -h -1 -W -Q "SET NOCOUNT ON; SELECT CONVERT(nvarchar(4000), SERVERPROPERTY('InstanceDefaultBackupPath'));"
    if ($LASTEXITCODE -ne 0 -or -not $defaultBackupPath) {
        throw 'Pass -BackupDirectory or configure the SQL Server instance backup directory.'
    }
    $BackupDirectory = $defaultBackupPath.Trim()
}

$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
New-Item -ItemType Directory -Path $BackupDirectory -Force | Out-Null
$resolvedBackupDirectory = [IO.Path]::GetFullPath((Resolve-Path $BackupDirectory).Path)
if ($resolvedBackupDirectory.StartsWith($repositoryRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Database backups must be stored outside the repository.'
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$uniqueSuffix = [Guid]::NewGuid().ToString('N').Substring(0, 8)
$nameParts = @($Database, $timestamp, $BackupLabel, $uniqueSuffix) | Where-Object { $_ }
$backupPath = Join-Path $resolvedBackupDirectory ("{0}.bak" -f ($nameParts -join '-'))
if (Test-Path $backupPath) {
    throw "Backup path already exists; refusing to overwrite '$backupPath'."
}

$escapedPath = $backupPath.Replace("'", "''")
$query = "BACKUP DATABASE [$Database] TO DISK = N'$escapedPath' WITH COPY_ONLY, CHECKSUM, STATS = 10; RESTORE VERIFYONLY FROM DISK = N'$escapedPath' WITH CHECKSUM;"
& $sqlcmdCommand.Source -S $Server -E -b -Q $query
if ($LASTEXITCODE -ne 0) {
    throw "Backup or backup verification failed for '$Database'."
}

Write-Output $backupPath