data "aws_caller_identity" "current" {
  count = var.account_id == null ? 1 : 0
}

locals {
  account_id = var.account_id != null ? var.account_id : data.aws_caller_identity.current[0].account_id

  common_tags = {
    Project     = "SouthernCrossConnect"
    Environment = var.env
    ManagedBy   = "terraform"
    Module      = "iam-assurance"
  }
}

data "aws_iam_policy_document" "assurance_boundary" {
  #checkov:skip=CKV_AWS_107:INV-5 IAM permissions boundary ceiling only (grants zero standalone permissions; bounded roles require service actions on "*" across E01-E06).
  #checkov:skip=CKV_AWS_108:INV-5 IAM permissions boundary ceiling only (grants zero standalone permissions; data access is governed by each role's identity policy).
  #checkov:skip=CKV_AWS_109:INV-5 IAM permissions boundary ceiling only (explicitly denies iam:DeleteRolePermissionsBoundary and iam:PutRolePermissionsBoundary).
  #checkov:skip=CKV_AWS_110:INV-5 IAM permissions boundary ceiling only (grants zero standalone privileges; iam:PassRole ceiling is required for ECS/Lambda roles).
  #checkov:skip=CKV_AWS_111:INV-5 IAM permissions boundary ceiling only (grants zero standalone write access; resources = ["*"] is required for a multi-service boundary).
  #checkov:skip=CKV_AWS_356:INV-5 IAM permissions boundary ceiling requires resources = ["*"] across E01-E06 services while identity policies scope exact ARNs.
  statement {
    sid       = "AllowScopedPlatformOperations"
    effect    = "Allow"
    resources = ["*"]

    actions = [
      "cloudwatch:*",
      "dynamodb:*",
      "ec2:*",
      "ec2messages:*",
      "ecr:*",
      "ecs:*",
      "elasticloadbalancing:*",
      "events:*",
      "iam:Get*",
      "iam:List*",
      "iam:PassRole",
      "kms:CreateGrant",
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*",
      "lambda:*",
      "logs:*",
      "rds:*",
      "s3:*",
      "secretsmanager:*",
      "sqs:*",
      "ssm:*",
      "ssmmessages:*",
      "sts:AssumeRole",
      "sts:GetCallerIdentity",
      "xray:*",
    ]
  }

  statement {
    sid       = "DenyAssuranceGuardrailViolations"
    effect    = "Deny"
    resources = ["*"]

    actions = [
      "iam:CreateUser",
      "iam:CreateAccessKey",
      "iam:DeleteRolePermissionsBoundary",
      "iam:PutRolePermissionsBoundary",
      "cloudtrail:StopLogging",
      "cloudtrail:DeleteTrail",
      "kms:ScheduleKeyDeletion",
    ]
  }
}

resource "aws_iam_policy" "assurance_boundary" {
  name        = "assurance_boundary-${var.env}"
  description = "Assurance IAM permission boundary attached to all SouthernCross Connect Terraform IAM roles (INV-5)."
  policy      = data.aws_iam_policy_document.assurance_boundary.json

  tags = merge(local.common_tags, {
    Name = "assurance_boundary-${var.env}"
  })
}
