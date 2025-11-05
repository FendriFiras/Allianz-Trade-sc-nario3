module "backup" {
  source = "../../"

  plan_name  = "daily-backup"
  vault_name = "production-vault"

  backup_frequency_cron = "cron(0 5 * * ? *)"
  backup_retention_days = 30

  selection_tags = {
    ToBackup = "true"
    Owner    = "DevOps"
  }
}
