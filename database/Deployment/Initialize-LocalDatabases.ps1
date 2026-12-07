param(
    [string]$Server = 'localhost',

    [ValidateSet('Development', 'Staging', 'Production', 'All')]
    [string]$Environment = 'Development',

    [string]$BackupDirectory,
    [switch]$ConfirmProduction,
    [switch]$AdoptExistingSchema
)

$ErrorActionPreference = 'Stop'
$sqlcmdCommand = Get-Command sqlcmd -ErrorAction Stop
$sqlcmdPath = $sqlcmdCommand.Source

$databaseMap = [ordered]@{
    Development = 'GURPS_Dev'
    Staging = 'GURPS_Staging'
    Production = 'GURPS'
}

$environments = if ($Environment -eq 'All') { @('Development', 'Staging', 'Production') } else { @($Environment) }
if ($environments -contains 'Production' -and -not $ConfirmProduction) {
    throw 'Creating or deploying the production database requires -ConfirmProduction.'
}

foreach ($targetEnvironment in $environments) {
    $database = $databaseMap[$targetEnvironment]
    $createQuery = "IF DB_ID(N'$database') IS NULL BEGIN CREATE DATABASE [$database]; PRINT N'Created $database'; END ELSE PRINT N'$database already exists; leaving it intact.';"
    & $sqlcmdPath -S $Server -E -b -Q $createQuery
    if ($LASTEXITCODE -ne 0) {
        throw "Could not create or inspect database '$database'."
    }

    $deployArguments = @{
        Server = $Server
        Database = $database
        Environment = $targetEnvironment
    }
    if ($targetEnvironment -eq 'Production') {
        $deployArguments.ConfirmProduction = $true
    }
    if ($BackupDirectory) {
        $deployArguments.BackupDirectory = $BackupDirectory
    }
    if ($AdoptExistingSchema) {
        $deployArguments.AdoptExistingSchema = $true
    }

    & (Join-Path $PSScriptRoot 'Deploy-Database.ps1') @deployArguments
}