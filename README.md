# AWS Backup Terraform Module

A production-ready Terraform module for creating AWS Backup plans with WORM protection, cross-region, and cross-account backup capabilities.

## Features

- ✅ **Automated Backup Plans** - Schedule-based backups with configurable retention
- 🔒 **WORM Protection** - Vault Lock for immutable backups (compliance-ready)
- 🌍 **Cross-Region Copy** - Disaster recovery with geo-redundancy
- 🏢 **Cross-Account Copy** - Centralized backup management
- 🔐 **KMS Encryption** - Optional customer-managed encryption keys
- 🏷️ **Tag-Based Selection** - Flexible resource targeting

## Usage

### Basic Example

```hcl
module "backup" {
  source = "./path-to-module"

  plan_name  = "daily-backup"
  vault_name = "production-vault"
  
  backup_frequency_cron = "cron(0 5 * * ? *)"  # Daily at 5 AM UTC
  backup_retention_days = 30

  selection_tags = {
    ToBackup = "true"
    Owner    = "DevOps"
  }
}
```

### Advanced Example with WORM and Cross-Region Copy

```hcl
module "backup" {
  source = "./path-to-module"

  plan_name  = "critical-backup"
  vault_name = "critical-vault"
  
  backup_frequency_cron = "cron(0 2 * * ? *)"
  backup_retention_days = 90

  # WORM Protection
  enable_vault_lock             = true
  vault_lock_min_retention_days = 30

  # Cross-Region DR
  enable_cross_region_copy              = true
  cross_region_destination_vault_arn    = "arn:aws:backup:eu-west-1:123456789012:backup-vault:dr-vault"
  cross_region_copy_retention_days      = 180

  # Cross-Account Central Backup
  enable_cross_account_copy             = true
  cross_account_destination_vault_arn   = "arn:aws:backup:us-east-1:987654321098:backup-vault:central-vault"
  cross_account_copy_retention_days     = 365

  # Encryption
  kms_key_arn_vault = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"

  selection_tags = {
    ToBackup    = "true"
    Environment = "production"
  }
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `plan_name` | Name for the backup plan | `string` | - | yes |
| `vault_name` | Name for the backup vault | `string` | - | yes |
| `backup_frequency_cron` | Cron expression for backup frequency | `string` | `"cron(0 5 * * ? *)"` | no |
| `backup_retention_days` | Number of days to retain primary backup | `number` | `30` | no |
| `selection_tags` | Map of tags for resource selection | `map(string)` | `{"ToBackup" = "true"}` | no |
| `kms_key_arn_vault` | KMS key ARN for vault encryption | `string` | `null` | no |
| `enable_vault_lock` | Enable WORM Vault Lock (⚠️ irreversible) | `bool` | `false` | no |
| `vault_lock_min_retention_days` | Minimum retention period for vault lock | `number` | `7` | no |
| `enable_cross_region_copy` | Enable cross-region copy | `bool` | `false` | no |
| `cross_region_destination_vault_arn` | Destination vault ARN (other region) | `string` | `null` | no |
| `cross_region_copy_retention_days` | Retention for cross-region copy | `number` | `90` | no |
| `enable_cross_account_copy` | Enable cross-account copy | `bool` | `false` | no |
| `cross_account_destination_vault_arn` | Destination vault ARN (other account) | `string` | `null` | no |
| `cross_account_copy_retention_days` | Retention for cross-account copy | `number` | `365` | no |

## Outputs

| Name | Description |
|------|-------------|
| `backup_plan_id` | The ID of the created backup plan |
| `backup_vault_arn` | The ARN of the created backup vault |
| `backup_vault_name` | The name of the created backup vault |
| `backup_service_role_arn` | The ARN of the IAM role used by AWS Backup |

## Requirements

- Terraform >= 1.0
- AWS Provider >= 4.0

## Important Notes

⚠️ **Vault Lock Warning**: Once enabled and the grace period expires (3 days), Vault Lock is **permanent and irreversible**. Backups cannot be deleted before the minimum retention period, even by root users.

## Resource Tagging

Tag your AWS resources to enable automatic backup:

```hcl
resource "aws_instance" "app" {
  # ... other configuration ...
  
  tags = {
    ToBackup = "true"
    Owner    = "DevOps"
  }
}
```

## License

MIT

## Author

Allianz Trade - Infrastructure Team
