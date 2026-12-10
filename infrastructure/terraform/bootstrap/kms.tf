data "aws_caller_identity" "current" {
  count = var.account_id == null ? 1 : 0
}

locals {
  account_id = var.account_id != null ? var.account_id : data.aws_caller_identity.current[0].account_id

  common_tags = {
    Project     = "SouthernCrossConnect"
    Environment = var.env
    ManagedBy   = "terraform"
    Layer       = "bootstrap"
  }
}

data "aws_iam_policy_document" "state_kms" {
  #checkov:skip=CKV_AWS_109:AWS KMS key policies mandate Resource = "*" (applies only to the attached CMK, scoped to account root and S3 via aws:SourceAccount).
  #checkov:skip=CKV_AWS_111:AWS KMS key policies mandate Resource = "*" (applies only to the attached CMK, scoped to account root and S3 via aws:SourceAccount).
  #checkov:skip=CKV_AWS_356:AWS KMS key policies mandate Resource = "*" because KMS key policies are self-referential to the CMK.
  statement {
    sid    = "EnableAccountRootAdministration"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowS3StateEncryption"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

data "aws_iam_policy_document" "regional_cmk" {
  #checkov:skip=CKV_AWS_109:AWS KMS key policies mandate Resource = "*" (applies only to the attached CMK, scoped to account root and AWS services via aws:SourceAccount).
  #checkov:skip=CKV_AWS_111:AWS KMS key policies mandate Resource = "*" (applies only to the attached CMK, scoped to account root and AWS services via aws:SourceAccount).
  #checkov:skip=CKV_AWS_356:AWS KMS key policies mandate Resource = "*" because KMS key policies are self-referential to the CMK.
  statement {
    sid    = "EnableAccountRootAdministration"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowCloudWatchLogsEncryption"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "logs.${var.aws_region}.amazonaws.com",
        "logs.${var.dr_region}.amazonaws.com",
      ]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }

  statement {
    sid    = "AllowCoreDataServicesEncryption"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "rds.amazonaws.com",
        "secretsmanager.amazonaws.com",
        "s3.amazonaws.com",
      ]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "kms:CreateGrant",
    ]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

resource "aws_kms_key" "state" {
  description             = "SouthernCross Connect (${var.env}) Terraform remote state CMK"
  deletion_window_in_days = var.deletion_window_days
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.state_kms.json

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-state-cmk"
  })
}

resource "aws_kms_alias" "state" {
  name          = "alias/southerncross-${var.env}-state"
  target_key_id = aws_kms_key.state.key_id
}

resource "aws_kms_key" "primary" {
  description             = "SouthernCross Connect (${var.env}) primary region (${var.aws_region}) persistent CMK"
  deletion_window_in_days = var.deletion_window_days
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.regional_cmk.json

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-cmk"
  })
}

resource "aws_kms_alias" "primary" {
  name          = "alias/southerncross-${var.env}-primary"
  target_key_id = aws_kms_key.primary.key_id
}

resource "aws_kms_key" "dr" {
  provider                = aws.dr
  description             = "SouthernCross Connect (${var.env}) DR region (${var.dr_region}) persistent CMK"
  deletion_window_in_days = var.deletion_window_days
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.regional_cmk.json

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-cmk"
  })
}

resource "aws_kms_alias" "dr" {
  provider      = aws.dr
  name          = "alias/southerncross-${var.env}-dr"
  target_key_id = aws_kms_key.dr.key_id
}
