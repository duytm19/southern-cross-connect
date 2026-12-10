output "primary_vpc_id" {
  description = "ID of the primary Sydney VPC (10.0.0.0/16)."
  value       = aws_vpc.primary.id
}

output "dr_vpc_id" {
  description = "ID of the DR Melbourne warm-standby VPC (10.1.0.0/16)."
  value       = aws_vpc.dr.id
}

output "public_subnet_ids" {
  description = "Ordered list of primary public subnet IDs across 3 AZs."
  value       = aws_subnet.primary_public[*].id
}

output "private_subnet_ids" {
  description = "Ordered list of primary private_compute subnet IDs across 3 AZs."
  value       = aws_subnet.primary_private[*].id
}

output "isolated_subnet_ids" {
  description = "Ordered list of primary isolated_data subnet IDs across 3 AZs."
  value       = aws_subnet.primary_isolated[*].id
}

output "dr_public_subnet_ids" {
  description = "Ordered list of DR public subnet IDs across 2 AZs."
  value       = aws_subnet.dr_public[*].id
}

output "dr_private_subnet_ids" {
  description = "Ordered list of DR private_compute subnet IDs across 2 AZs."
  value       = aws_subnet.dr_private[*].id
}

output "dr_isolated_subnet_ids" {
  description = "Ordered list of DR isolated_data subnet IDs across 2 AZs."
  value       = aws_subnet.dr_isolated[*].id
}

output "gateway_vpce_s3_id" {
  description = "ID of the primary VPC S3 Gateway Endpoint."
  value       = aws_vpc_endpoint.s3.id
}

output "gateway_vpce_dynamodb_id" {
  description = "ID of the primary VPC DynamoDB Gateway Endpoint."
  value       = aws_vpc_endpoint.dynamodb.id
}

output "sg_alb_edge_id" {
  description = "ID of the public edge ALB security group."
  value       = aws_security_group.sg_alb_edge.id
}

output "sg_internal_alb_adapter_id" {
  description = "ID of the internal adapter ALB security group."
  value       = aws_security_group.sg_internal_alb_adapter.id
}

output "sg_lambda_contact_id" {
  description = "ID of the contact Lambda security group."
  value       = aws_security_group.sg_lambda_contact.id
}

output "sg_core_adapter_id" {
  description = "ID of the core banking adapter security group."
  value       = aws_security_group.sg_core_adapter.id
}

output "sg_recon_guard_id" {
  description = "ID of the recon-guard worker security group."
  value       = aws_security_group.sg_recon_guard.id
}

output "sg_linux_bridge_redis_id" {
  description = "ID of the EC2 Linux bridge and lab Redis security group."
  value       = aws_security_group.sg_linux_bridge_redis.id
}

output "sg_rds_core_ledger_id" {
  description = "ID of the isolated core ledger RDS security group."
  value       = aws_security_group.sg_rds_core_ledger.id
}

output "sg_vpce_interface_id" {
  description = "ID of the Interface VPC Endpoints security group."
  value       = aws_security_group.sg_vpce_interface.id
}

output "dr_sg_rds_replica_id" {
  description = "ID of the DR isolated RDS read replica security group."
  value       = aws_security_group.dr_sg_rds_replica.id
}
