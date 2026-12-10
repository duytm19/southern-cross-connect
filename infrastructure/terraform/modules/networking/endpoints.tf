locals {
  interface_vpce_services = [
    "kms",
    "secretsmanager",
    "ssm",
    "ssmmessages",
    "ec2messages",
    "logs",
    "ecr.api",
    "ecr.dkr",
    "sqs",
    "events",
    "sts",
    "monitoring",
  ]
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.primary.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = aws_route_table.primary_private[*].id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-vpce-s3"
  })
}

resource "aws_vpc_endpoint" "dynamodb" {
  vpc_id            = aws_vpc.primary.id
  service_name      = "com.amazonaws.${var.aws_region}.dynamodb"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = aws_route_table.primary_private[*].id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-vpce-dynamodb"
  })
}

resource "aws_vpc_endpoint" "interface" {
  for_each = var.enable_interface_vpce ? toset(local.interface_vpce_services) : toset([])

  vpc_id              = aws_vpc.primary.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.primary_private[*].id
  security_group_ids  = [aws_security_group.sg_vpce_interface.id]
  private_dns_enabled = true

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-vpce-${replace(each.value, ".", "-")}"
  })
}
