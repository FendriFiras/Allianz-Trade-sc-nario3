module "backup" {
  source = "../../"

  plan_name  = "critical-backup"
  vault_name = "critical-vault"

  backup_frequency_cron = "cron(0 2 * * ? *)"
  backup_retention_days = 90

  # WORM Protection
  enable_vault_lock             = true
  vault_lock_min_retention_days = 30

  # Cross-Region DR
  enable_cross_region_copy           = true
  cross_region_destination_vault_arn = "arn:aws:backup:eu-west-1:123456789012:backup-vault:dr-vault"
  cross_region_copy_retention_days   = 180

  # Cross-Account Central Backup
  enable_cross_account_copy           = true
  cross_account_destination_vault_arn = "arn:aws:backup:us-east-1:987654321098:backup-vault:central-vault"
  cross_account_copy_retention_days   = 365

  # Encryption
  kms_key_arn_vault = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"

  selection_tags = {
    ToBackup    = "true"
    Environment = "production"
  }
}

output "backup_plan_id" {
  value = module.backup.backup_plan_id
}

output "backup_vault_arn" {
  value = module.backup.backup_vault_arn
}
