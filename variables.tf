variable "plan_name" {
  description = "Name for the backup plan."
  type        = string
}

variable "vault_name" {
  description = "Name for the backup vault."
  type        = string
}

variable "backup_frequency_cron" {
  description = "Cron expression for the backup frequency (e.g., 'cron(0 5 * * ? *)')."
  type        = string
  default     = "cron(0 5 * * ? *)"
}

variable "backup_retention_days" {
  description = "Number of days to retain the primary backup."
  type        = number
  default     = 30
}

variable "selection_tags" {
  description = "A map of tags to use for resource selection. Resources must match all tags."
  type        = map(string)
  default = {
    "ToBackup" = "true"
  }
}

variable "kms_key_arn_vault" {
  description = "KMS key ARN for encrypting the backup vault."
  type        = string
  default     = null
}

variable "enable_vault_lock" {
  description = "Enable WORM Vault Lock. WARNING: This is irreversible after the grace period."
  type        = bool
  default     = false
}

variable "vault_lock_min_retention_days" {
  description = "The minimum retention period for the vault lock."
  type        = number
  default     = 7
}

variable "enable_cross_region_copy" {
  description = "Flag to enable cross-region copy."
  type        = bool
  default     = false
}

variable "cross_region_destination_vault_arn" {
  description = "ARN of the destination vault in another region."
  type        = string
  default     = null
}

variable "cross_region_copy_retention_days" {
  description = "Retention period for the cross-region copy."
  type        = number
  default     = 90
}

variable "enable_cross_account_copy" {
  description = "Flag to enable cross-account copy."
  type        = bool
  default     = false
}

variable "cross_account_destination_vault_arn" {
  description = "ARN of the destination vault in the central backup account."
  type        = string
  default     = null
}

variable "cross_account_copy_retention_days" {
  description = "Retention period for the cross-account copy."
  type        = number
  default     = 365
}
