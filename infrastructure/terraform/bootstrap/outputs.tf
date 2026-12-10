output "state_bucket_name" {
  description = "Name of the KMS-encrypted S3 bucket storing Terraform remote state."
  value       = aws_s3_bucket.tfstate.bucket
}

output "state_lock_table_name" {
  description = "Name of the DynamoDB table used for Terraform state locking."
  value       = aws_dynamodb_table.lock.name
}

output "state_kms_key_arn" {
  description = "ARN of the persistent KMS CMK encrypting Terraform state and lock table."
  value       = aws_kms_key.state.arn
}

output "primary_kms_cmk_arn" {
  description = "ARN of the persistent primary-region KMS CMK."
  value       = aws_kms_key.primary.arn
}

output "dr_kms_cmk_arn" {
  description = "ARN of the persistent DR-region KMS CMK."
  value       = aws_kms_key.dr.arn
}
