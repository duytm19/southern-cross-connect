data "aws_ec2_managed_prefix_list" "cloudfront_origin_facing" {
  count = var.cloudfront_prefix_list_id == null ? 1 : 0
  name  = "com.amazonaws.global.cloudfront.origin-facing"
}

locals {
  cloudfront_prefix_list_id = (
    var.cloudfront_prefix_list_id != null
    ? var.cloudfront_prefix_list_id
    : data.aws_ec2_managed_prefix_list.cloudfront_origin_facing[0].id
  )

  gateway_vpce_prefix_lists = {
    s3       = aws_vpc_endpoint.s3.prefix_list_id
    dynamodb = aws_vpc_endpoint.dynamodb.prefix_list_id
  }

  dr_private_cidrs = {
    az_a = "10.1.11.0/24"
    az_b = "10.1.12.0/24"
  }
}

# --- 1. sg_alb_edge (Public Tier) ---

resource "aws_security_group" "sg_alb_edge" {
  name        = "southerncross-${var.env}-sg-alb-edge"
  description = "Public edge ALB security group accepting HTTPS 443 solely from CloudFront origin-facing prefix list."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-alb-edge"
    Tier = "public"
  })
}

resource "aws_vpc_security_group_ingress_rule" "alb_edge_443_cloudfront" {
  security_group_id = aws_security_group.sg_alb_edge.id
  description       = "Allow HTTPS 443 ingress from CloudFront origin-facing managed prefix list."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = local.cloudfront_prefix_list_id
}

resource "aws_vpc_security_group_egress_rule" "alb_edge_8443_internal_alb" {
  security_group_id            = aws_security_group.sg_alb_edge.id
  description                  = "Allow mTLS 8443 egress to internal adapter ALB."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_internal_alb_adapter.id
}

# --- 2. sg_internal_alb_adapter (Private Compute Tier) ---

resource "aws_security_group" "sg_internal_alb_adapter" {
  name        = "southerncross-${var.env}-sg-internal-alb-adapter"
  description = "Internal ALB security group mediating mTLS 8443 traffic to core banking adapter."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-internal-alb-adapter"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_ingress_rule" "internal_alb_8443_lambda_contact" {
  security_group_id            = aws_security_group.sg_internal_alb_adapter.id
  description                  = "Allow 8443 ingress from contact Lambda security group."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_lambda_contact.id
}

resource "aws_vpc_security_group_ingress_rule" "internal_alb_8443_alb_edge" {
  security_group_id            = aws_security_group.sg_internal_alb_adapter.id
  description                  = "Allow 8443 ingress from public edge ALB security group."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_alb_edge.id
}

resource "aws_vpc_security_group_egress_rule" "internal_alb_8443_core_adapter" {
  security_group_id            = aws_security_group.sg_internal_alb_adapter.id
  description                  = "Allow mTLS 8443 egress to core banking adapter security group."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_core_adapter.id
}

# --- 3. sg_lambda_contact (Private Compute Tier) ---

resource "aws_security_group" "sg_lambda_contact" {
  name        = "southerncross-${var.env}-sg-lambda-contact"
  description = "Private compute security group for contact Lambdas (zero ingress)."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-lambda-contact"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_6379_redis" {
  security_group_id            = aws_security_group.sg_lambda_contact.id
  description                  = "Allow Redis 6379 egress to Linux bridge lab Redis."
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6379
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_8443_internal_alb" {
  security_group_id            = aws_security_group.sg_lambda_contact.id
  description                  = "Allow mTLS 8443 egress to internal adapter ALB."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_internal_alb_adapter.id
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_4317_otel" {
  security_group_id            = aws_security_group.sg_lambda_contact.id
  description                  = "Allow OTLP gRPC 4317 egress to Linux bridge collector."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_4318_otel" {
  security_group_id            = aws_security_group.sg_lambda_contact.id
  description                  = "Allow OTLP HTTP 4318 egress to Linux bridge collector."
  ip_protocol                  = "tcp"
  from_port                    = 4318
  to_port                      = 4318
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_443_gateway_vpce" {
  for_each = local.gateway_vpce_prefix_lists

  security_group_id = aws_security_group.sg_lambda_contact.id
  description       = "Allow HTTPS 443 egress to ${each.key} Gateway VPC Endpoint prefix list."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = each.value
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_443_interface_vpce" {
  security_group_id            = aws_security_group.sg_lambda_contact.id
  description                  = "Allow HTTPS 443 egress to Interface VPC Endpoints."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_vpce_interface.id
}

resource "aws_vpc_security_group_egress_rule" "lambda_contact_443_nat" {
  security_group_id = aws_security_group.sg_lambda_contact.id
  description       = "Allow HTTPS 443 outbound egress via NAT when interface VPCE is disabled."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# --- 4. sg_core_adapter (Private Compute Tier) ---

resource "aws_security_group" "sg_core_adapter" {
  name        = "southerncross-${var.env}-sg-core-adapter"
  description = "Private compute security group for core banking adapter service."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-core-adapter"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_ingress_rule" "core_adapter_8443_internal_alb" {
  security_group_id            = aws_security_group.sg_core_adapter.id
  description                  = "Allow mTLS 8443 ingress from internal adapter ALB."
  ip_protocol                  = "tcp"
  from_port                    = 8443
  to_port                      = 8443
  referenced_security_group_id = aws_security_group.sg_internal_alb_adapter.id
}

resource "aws_vpc_security_group_egress_rule" "core_adapter_5432_rds" {
  security_group_id            = aws_security_group.sg_core_adapter.id
  description                  = "Allow PostgreSQL mTLS 5432 egress to core ledger RDS."
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.sg_rds_core_ledger.id
}

resource "aws_vpc_security_group_egress_rule" "core_adapter_4317_otel" {
  security_group_id            = aws_security_group.sg_core_adapter.id
  description                  = "Allow OTLP gRPC 4317 egress to Linux bridge collector."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

resource "aws_vpc_security_group_egress_rule" "core_adapter_443_gateway_vpce" {
  for_each = local.gateway_vpce_prefix_lists

  security_group_id = aws_security_group.sg_core_adapter.id
  description       = "Allow HTTPS 443 egress to ${each.key} Gateway VPC Endpoint prefix list."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = each.value
}

resource "aws_vpc_security_group_egress_rule" "core_adapter_443_interface_vpce" {
  security_group_id            = aws_security_group.sg_core_adapter.id
  description                  = "Allow HTTPS 443 egress to Interface VPC Endpoints."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_vpce_interface.id
}

resource "aws_vpc_security_group_egress_rule" "core_adapter_443_nat" {
  security_group_id = aws_security_group.sg_core_adapter.id
  description       = "Allow HTTPS 443 outbound egress via NAT when interface VPCE is disabled."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# --- 5. sg_recon_guard (Private Compute Tier) ---

resource "aws_security_group" "sg_recon_guard" {
  name        = "southerncross-${var.env}-sg-recon-guard"
  description = "Private compute security group for recon-guard worker (zero ingress)."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-recon-guard"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_egress_rule" "recon_guard_5432_rds" {
  security_group_id            = aws_security_group.sg_recon_guard.id
  description                  = "Allow PostgreSQL mTLS 5432 egress to core ledger RDS."
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.sg_rds_core_ledger.id
}

resource "aws_vpc_security_group_egress_rule" "recon_guard_4317_otel" {
  security_group_id            = aws_security_group.sg_recon_guard.id
  description                  = "Allow OTLP gRPC 4317 egress to Linux bridge collector."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

resource "aws_vpc_security_group_egress_rule" "recon_guard_443_gateway_vpce" {
  for_each = local.gateway_vpce_prefix_lists

  security_group_id = aws_security_group.sg_recon_guard.id
  description       = "Allow HTTPS 443 egress to ${each.key} Gateway VPC Endpoint prefix list."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = each.value
}

resource "aws_vpc_security_group_egress_rule" "recon_guard_443_interface_vpce" {
  security_group_id            = aws_security_group.sg_recon_guard.id
  description                  = "Allow HTTPS 443 egress to Interface VPC Endpoints."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_vpce_interface.id
}

resource "aws_vpc_security_group_egress_rule" "recon_guard_443_nat" {
  security_group_id = aws_security_group.sg_recon_guard.id
  description       = "Allow HTTPS 443 outbound egress via NAT when interface VPCE is disabled."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# --- 6. sg_linux_bridge_redis (Private Compute Tier, Zero SSH Port 22) ---

resource "aws_security_group" "sg_linux_bridge_redis" {
  name        = "southerncross-${var.env}-sg-linux-bridge-redis"
  description = "Private compute security group for EC2 Linux bridge and lab Redis (zero port 22 SSH)."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-linux-bridge-redis"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_ingress_rule" "linux_bridge_6379_lambda_contact" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow Redis 6379 ingress solely from contact Lambda."
  ip_protocol                  = "tcp"
  from_port                    = 6379
  to_port                      = 6379
  referenced_security_group_id = aws_security_group.sg_lambda_contact.id
}

resource "aws_vpc_security_group_ingress_rule" "linux_bridge_4317_lambda_contact" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow OTLP gRPC 4317 ingress from contact Lambda."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_lambda_contact.id
}

resource "aws_vpc_security_group_ingress_rule" "linux_bridge_4317_core_adapter" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow OTLP gRPC 4317 ingress from core adapter."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_core_adapter.id
}

resource "aws_vpc_security_group_ingress_rule" "linux_bridge_4317_recon_guard" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow OTLP gRPC 4317 ingress from recon guard."
  ip_protocol                  = "tcp"
  from_port                    = 4317
  to_port                      = 4317
  referenced_security_group_id = aws_security_group.sg_recon_guard.id
}

resource "aws_vpc_security_group_ingress_rule" "linux_bridge_4318_lambda_contact" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow OTLP HTTP 4318 ingress from contact Lambda."
  ip_protocol                  = "tcp"
  from_port                    = 4318
  to_port                      = 4318
  referenced_security_group_id = aws_security_group.sg_lambda_contact.id
}

resource "aws_vpc_security_group_egress_rule" "linux_bridge_443_gateway_vpce" {
  for_each = local.gateway_vpce_prefix_lists

  security_group_id = aws_security_group.sg_linux_bridge_redis.id
  description       = "Allow HTTPS 443 egress to ${each.key} Gateway VPC Endpoint prefix list."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  prefix_list_id    = each.value
}

resource "aws_vpc_security_group_egress_rule" "linux_bridge_443_interface_vpce" {
  security_group_id            = aws_security_group.sg_linux_bridge_redis.id
  description                  = "Allow HTTPS 443 egress to Interface VPC Endpoints (SSM and Logs)."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_vpce_interface.id
}

resource "aws_vpc_security_group_egress_rule" "linux_bridge_443_nat" {
  security_group_id = aws_security_group.sg_linux_bridge_redis.id
  description       = "Allow HTTPS 443 outbound egress via NAT when interface VPCE is disabled."
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# --- 7. sg_rds_core_ledger (Isolated Data Tier) ---

resource "aws_security_group" "sg_rds_core_ledger" {
  name        = "southerncross-${var.env}-sg-rds-core-ledger"
  description = "Isolated data tier security group for core ledger RDS PostgreSQL (zero egress)."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-rds-core-ledger"
    Tier = "isolated_data"
  })
}

resource "aws_vpc_security_group_ingress_rule" "rds_5432_core_adapter" {
  security_group_id            = aws_security_group.sg_rds_core_ledger.id
  description                  = "Allow PostgreSQL 5432 ingress from core adapter."
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.sg_core_adapter.id
}

resource "aws_vpc_security_group_ingress_rule" "rds_5432_recon_guard" {
  security_group_id            = aws_security_group.sg_rds_core_ledger.id
  description                  = "Allow PostgreSQL 5432 ingress from recon guard."
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  referenced_security_group_id = aws_security_group.sg_recon_guard.id
}

# --- 8. sg_vpce_interface (Private Compute Tier) ---

resource "aws_security_group" "sg_vpce_interface" {
  name        = "southerncross-${var.env}-sg-vpce-interface"
  description = "Private compute security group for Interface VPC Endpoints (zero egress)."
  vpc_id      = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-sg-vpce-interface"
    Tier = "private_compute"
  })
}

resource "aws_vpc_security_group_ingress_rule" "vpce_443_lambda_contact" {
  security_group_id            = aws_security_group.sg_vpce_interface.id
  description                  = "Allow HTTPS 443 ingress from contact Lambda."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_lambda_contact.id
}

resource "aws_vpc_security_group_ingress_rule" "vpce_443_core_adapter" {
  security_group_id            = aws_security_group.sg_vpce_interface.id
  description                  = "Allow HTTPS 443 ingress from core adapter."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_core_adapter.id
}

resource "aws_vpc_security_group_ingress_rule" "vpce_443_recon_guard" {
  security_group_id            = aws_security_group.sg_vpce_interface.id
  description                  = "Allow HTTPS 443 ingress from recon guard."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_recon_guard.id
}

resource "aws_vpc_security_group_ingress_rule" "vpce_443_linux_bridge" {
  security_group_id            = aws_security_group.sg_vpce_interface.id
  description                  = "Allow HTTPS 443 ingress from Linux bridge."
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
  referenced_security_group_id = aws_security_group.sg_linux_bridge_redis.id
}

# --- 9. dr_sg_rds_replica (DR Isolated Data Tier, ap-southeast-4) ---

resource "aws_security_group" "dr_sg_rds_replica" {
  region      = var.dr_region
  name        = "southerncross-${var.env}-dr-sg-rds-replica"
  description = "DR isolated data tier security group for RDS read replica accepting 5432 from DR private_compute CIDRs."
  vpc_id      = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-sg-rds-replica"
    Tier = "isolated_data"
  })
}

resource "aws_vpc_security_group_ingress_rule" "dr_rds_5432_private_compute" {
  for_each = local.dr_private_cidrs

  region            = var.dr_region
  security_group_id = aws_security_group.dr_sg_rds_replica.id
  description       = "Allow PostgreSQL 5432 ingress from DR private_compute ${each.key} (${each.value})."
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
  cidr_ipv4         = each.value
}
