variable "env" {
  type        = string
  description = "Deployment environment identifier (staging or prod)."

  validation {
    condition     = contains(["staging", "prod"], var.env)
    error_message = "env must be either \"staging\" or \"prod\"."
  }
}

variable "aws_region" {
  type        = string
  description = "Primary AWS region for SouthernCross Connect."
  default     = "ap-southeast-2"
}

variable "dr_region" {
  type        = string
  description = "Disaster recovery warm-standby AWS region for SouthernCross Connect."
  default     = "ap-southeast-4"
}

variable "account_id" {
  type        = string
  description = "Optional AWS account ID override for deterministic offline planning; falls back to caller identity when null."
  default     = null

  validation {
    condition     = var.account_id == null || can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be null or a 12-digit AWS account ID."
  }
}

variable "deletion_window_days" {
  type        = number
  description = "Number of days before KMS key deletion after scheduling."
  default     = 30

  validation {
    condition     = var.deletion_window_days >= 7 && var.deletion_window_days <= 30 && floor(var.deletion_window_days) == var.deletion_window_days
    error_message = "deletion_window_days must be an integer between 7 and 30."
  }
}

variable "state_bucket_prefix" {
  type        = string
  description = "Prefix for the Terraform remote state S3 bucket."
  default     = "southerncross-tfstate"
}

variable "lock_table_name" {
  type        = string
  description = "Name of the DynamoDB table used for Terraform state locking."
  default     = "terraform-state-lock"
}
