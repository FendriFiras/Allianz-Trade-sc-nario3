# 1. Create the Backup Vault
resource "aws_backup_vault" "main" {
  name        = var.vault_name
  kms_key_arn = var.kms_key_arn_vault
}

# 2. Apply WORM Vault Lock (if enabled)
resource "aws_backup_vault_lock_configuration" "main" {
  count = var.enable_vault_lock ? 1 : 0

  backup_vault_name   = aws_backup_vault.main.name
  min_retention_days  = var.vault_lock_min_retention_days
  changeable_for_days = 3
}

# 3. Create the IAM Role for AWS Backup
resource "aws_iam_role" "backup_service_role" {
  name = "AWSBackupServiceRole-${var.plan_name}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "backup_service_policy" {
  role       = aws_iam_role.backup_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

# 4. Create the Backup Plan
resource "aws_backup_plan" "main" {
  name = var.plan_name

  rule {
    rule_name         = "primary-rule"
    target_vault_name = aws_backup_vault.main.name
    schedule          = var.backup_frequency_cron

    lifecycle {
      delete_after = var.backup_retention_days
    }

    # Cross-Region Copy
    dynamic "copy_action" {
      for_each = var.enable_cross_region_copy ? [1] : []
      content {
        destination_vault_arn = var.cross_region_destination_vault_arn
        lifecycle {
          delete_after = var.cross_region_copy_retention_days
        }
      }
    }

    # Cross-Account Copy
    dynamic "copy_action" {
      for_each = var.enable_cross_account_copy ? [1] : []
      content {
        destination_vault_arn = var.cross_account_destination_vault_arn
        lifecycle {
          delete_after = var.cross_account_copy_retention_days
        }
      }
    }
  }

  tags = {
    Name = var.plan_name
  }
}

# 5. Create the Resource Selection
resource "aws_backup_selection" "main" {
  name         = "${var.plan_name}-selection"
  iam_role_arn = aws_iam_role.backup_service_role.arn
  plan_id      = aws_backup_plan.main.id

  dynamic "selection_tag" {
    for_each = var.selection_tags
    content {
      type  = "STRINGEQUALS"
      key   = selection_tag.key
      value = selection_tag.value
    }
  }

  depends_on = [aws_iam_role_policy_attachment.backup_service_policy]
}
