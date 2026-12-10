output "assurance_boundary_policy_arn" {
  description = "ARN of the assurance_boundary IAM permissions boundary policy."
  value       = aws_iam_policy.assurance_boundary.arn
}

output "ssm_bridge_instance_profile_name" {
  description = "Name of the SSM-only IAM instance profile for the EC2 Linux Bridge."
  value       = aws_iam_instance_profile.ssm_bridge.name
}

output "ssm_session_audit_bucket_name" {
  description = "Name of the KMS-encrypted versioned S3 bucket storing SSM session audit logs."
  value       = aws_s3_bucket.ssm_audit.bucket
}
