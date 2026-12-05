# Backup and Recovery

Backups are stored outside the repository. `Backup-Database.ps1` creates a timestamped, collision-resistant full copy-only backup with checksums and runs `RESTORE VERIFYONLY`. Production migration backups include the migration identifier in the filename. The script uses `-BackupDirectory`, then `GURPS_BACKUP_DIRECTORY`, then the SQL Server instance's configured backup directory. The SQL Server service identity must have write access to the selected directory.

```powershell
.\database\Deployment\Backup-Database.ps1 -Server localhost -Database GURPS_Dev -BackupDirectory "D:\GurpsSqlBackups"
```

Backups are not automatically deleted. Keep a documented, environment-appropriate retention schedule and review files before manually removing any. Keep backup files off Git and protect them with filesystem access controls and encryption at rest.

Restoration verifies the backup before restoring. Existing targets require `-ReplaceExisting`; restoring the production database also requires `-ConfirmProduction`. Restores use the original database name embedded in the backup, so restore a backup to its matching environment database.

```powershell
.\database\Deployment\Restore-Database.ps1 -Server localhost -Database GURPS_Dev -BackupPath "D:\GurpsSqlBackups\GURPS_Dev-20261205-120000.bak" -ReplaceExisting
```

Test restoration against a designated non-production database first. Do not restore over production without a separately reviewed recovery decision and explicit confirmation.