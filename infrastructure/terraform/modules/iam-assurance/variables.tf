variable "env" {
  type        = string
  description = "Deployment environment identifier (staging or prod)."

  validation {
    condition     = contains(["staging", "prod"], var.env)
    error_message = "env must be either \"staging\" or \"prod\"."
  }
}

variable "primary_kms_cmk_arn" {
  type        = string
  description = "ARN of the persistent primary-region KMS CMK used to encrypt SSM session audit logs."

  validation {
    condition     = can(regex("^arn:aws:kms:[a-z0-9-]+:[0-9]{12}:key/[a-zA-Z0-9-]+$", var.primary_kms_cmk_arn))
    error_message = "primary_kms_cmk_arn must be a valid AWS KMS key ARN."
  }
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
