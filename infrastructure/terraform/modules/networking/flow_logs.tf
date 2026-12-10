data "aws_iam_policy_document" "vpc_flow_logs_assume_role" {
  statement {
    sid     = "AllowVPCFlowLogsAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "vpc_flow_logs" {
  name                 = "southerncross-${var.env}-vpc-flow-logs-role"
  assume_role_policy   = data.aws_iam_policy_document.vpc_flow_logs_assume_role.json
  permissions_boundary = var.assurance_boundary_policy_arn

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-vpc-flow-logs-role"
  })
}

resource "aws_cloudwatch_log_group" "primary_flow_logs" {
  name              = "/aws/vpc/southerncross-${var.env}-primary-flow-logs"
  retention_in_days = var.flow_log_retention_days
  kms_key_id        = var.primary_kms_cmk_arn

  tags = merge(local.common_tags, {
    Name = "/aws/vpc/southerncross-${var.env}-primary-flow-logs"
  })
}

resource "aws_cloudwatch_log_group" "dr_flow_logs" {
  region            = var.dr_region
  name              = "/aws/vpc/southerncross-${var.env}-dr-flow-logs"
  retention_in_days = var.flow_log_retention_days
  kms_key_id        = var.dr_kms_cmk_arn

  tags = merge(local.common_tags, {
    Name = "/aws/vpc/southerncross-${var.env}-dr-flow-logs"
  })
}

data "aws_iam_policy_document" "vpc_flow_logs_delivery" {
  statement {
    sid    = "AllowFlowLogsDelivery"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
    ]

    resources = [
      aws_cloudwatch_log_group.primary_flow_logs.arn,
      "${aws_cloudwatch_log_group.primary_flow_logs.arn}:*",
      aws_cloudwatch_log_group.dr_flow_logs.arn,
      "${aws_cloudwatch_log_group.dr_flow_logs.arn}:*",
    ]
  }
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name   = "southerncross-${var.env}-vpc-flow-logs-delivery"
  role   = aws_iam_role.vpc_flow_logs.id
  policy = data.aws_iam_policy_document.vpc_flow_logs_delivery.json
}

resource "aws_flow_log" "primary" {
  vpc_id               = aws_vpc.primary.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.primary_flow_logs.arn
  iam_role_arn         = aws_iam_role.vpc_flow_logs.arn

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-flow-log"
  })
}

resource "aws_flow_log" "dr" {
  region               = var.dr_region
  vpc_id               = aws_vpc.dr.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.dr_flow_logs.arn
  iam_role_arn         = aws_iam_role.vpc_flow_logs.arn

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-flow-log"
  })
}
