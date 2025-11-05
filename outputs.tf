output "backup_plan_id" {
  description = "The ID of the created backup plan."
  value       = aws_backup_plan.main.id
}

output "backup_vault_arn" {
  description = "The ARN of the created backup vault."
  value       = aws_backup_vault.main.arn
}

output "backup_vault_name" {
  description = "The name of the created backup vault."
  value       = aws_backup_vault.main.name
}

output "backup_service_role_arn" {
  description = "The ARN of the IAM role used by AWS Backup service."
  value       = aws_iam_role.backup_service_role.arn
}
