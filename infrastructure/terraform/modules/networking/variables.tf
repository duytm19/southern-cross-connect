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

variable "nat_gateway_count" {
  type        = number
  description = "Number of NAT Gateways in the primary VPC (1 for staging Lab, 3 for prod HA)."
  default     = 1

  validation {
    condition     = contains([1, 3], var.nat_gateway_count)
    error_message = "nat_gateway_count must be 1 or 3."
  }
}

variable "enable_interface_vpce" {
  type        = bool
  description = "Whether to provision the 12 Interface VPC Endpoints in primary private_compute subnets."
  default     = false
}

variable "primary_kms_cmk_arn" {
  type        = string
  description = "ARN of the persistent primary-region KMS CMK used to encrypt primary VPC Flow Logs."

  validation {
    condition     = can(regex("^arn:aws:kms:[a-z0-9-]+:[0-9]{12}:key/[a-zA-Z0-9-]+$", var.primary_kms_cmk_arn))
    error_message = "primary_kms_cmk_arn must be a valid AWS KMS key ARN."
  }
}

variable "dr_kms_cmk_arn" {
  type        = string
  description = "ARN of the persistent DR-region KMS CMK used to encrypt DR VPC Flow Logs."

  validation {
    condition     = can(regex("^arn:aws:kms:[a-z0-9-]+:[0-9]{12}:key/[a-zA-Z0-9-]+$", var.dr_kms_cmk_arn))
    error_message = "dr_kms_cmk_arn must be a valid AWS KMS key ARN."
  }
}

variable "assurance_boundary_policy_arn" {
  type        = string
  description = "ARN of the assurance_boundary IAM permissions boundary policy attached to module IAM roles (INV-5)."

  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:policy/.+$", var.assurance_boundary_policy_arn))
    error_message = "assurance_boundary_policy_arn must be a valid IAM policy ARN."
  }
}

variable "flow_log_retention_days" {
  type        = number
  description = "CloudWatch Logs retention period in days for VPC Flow Logs (must be a valid CloudWatch value >= 365)."
  default     = 365

  validation {
    condition     = contains([365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_log_retention_days)
    error_message = "flow_log_retention_days must be one of AWS CloudWatch Logs discrete retention values >= 365: 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653."
  }
}

variable "cloudfront_prefix_list_id" {
  type        = string
  description = "Optional AWS CloudFront origin-facing managed prefix list ID override for offline planning; queried via data source when null."
  default     = null

  validation {
    condition     = var.cloudfront_prefix_list_id == null || can(regex("^pl-[a-z0-9]+$", var.cloudfront_prefix_list_id))
    error_message = "cloudfront_prefix_list_id must be null or a valid prefix list ID (pl-*)."
  }
}
