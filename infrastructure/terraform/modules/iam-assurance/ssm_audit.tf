data "aws_iam_policy_document" "ssm_bridge_assume_role" {
  statement {
    sid     = "AllowEC2AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ssm_bridge" {
  name                 = "southerncross-${var.env}-ssm-bridge-role"
  assume_role_policy   = data.aws_iam_policy_document.ssm_bridge_assume_role.json
  permissions_boundary = aws_iam_policy.assurance_boundary.arn

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-ssm-bridge-role"
  })
}

resource "aws_iam_role_policy_attachment" "ssm_managed_instance_core" {
  role       = aws_iam_role.ssm_bridge.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_s3_bucket" "ssm_audit" {
  bucket = "southerncross-${var.env}-ssm-audit-${local.account_id}"

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-ssm-audit-${local.account_id}"
  })
}

resource "aws_s3_bucket_versioning" "ssm_audit" {
  bucket = aws_s3_bucket.ssm_audit.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ssm_audit" {
  bucket = aws_s3_bucket.ssm_audit.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.primary_kms_cmk_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "ssm_audit" {
  bucket = aws_s3_bucket.ssm_audit.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "ssm_audit" {
  bucket = aws_s3_bucket.ssm_audit.id

  rule {
    id     = "ssm-audit-retention"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 365
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

data "aws_iam_policy_document" "ssm_audit_bucket_policy" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.ssm_audit.arn,
      "${aws_s3_bucket.ssm_audit.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "ssm_audit" {
  bucket = aws_s3_bucket.ssm_audit.id
  policy = data.aws_iam_policy_document.ssm_audit_bucket_policy.json

  depends_on = [aws_s3_bucket_public_access_block.ssm_audit]
}

data "aws_iam_policy_document" "ssm_audit_delivery" {
  statement {
    sid    = "AllowSSMAuditS3Delivery"
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetEncryptionConfiguration",
    ]
    resources = [
      aws_s3_bucket.ssm_audit.arn,
      "${aws_s3_bucket.ssm_audit.arn}/*",
    ]
  }

  statement {
    sid    = "AllowPrimaryKMSForSSMAudit"
    effect = "Allow"

    actions = [
      "kms:GenerateDataKey",
      "kms:Decrypt",
      "kms:DescribeKey",
    ]
    resources = [var.primary_kms_cmk_arn]
  }
}

resource "aws_iam_policy" "ssm_audit_delivery" {
  name        = "southerncross-${var.env}-ssm-audit-delivery"
  description = "Least-privilege policy allowing EC2 Linux Bridge to deliver SSM session audit logs to KMS-encrypted S3."
  policy      = data.aws_iam_policy_document.ssm_audit_delivery.json

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-ssm-audit-delivery"
  })
}

resource "aws_iam_role_policy_attachment" "ssm_audit_delivery" {
  role       = aws_iam_role.ssm_bridge.name
  policy_arn = aws_iam_policy.ssm_audit_delivery.arn
}

resource "aws_iam_instance_profile" "ssm_bridge" {
  name = "southerncross-${var.env}-ssm-bridge"
  role = aws_iam_role.ssm_bridge.name

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-ssm-bridge"
  })
}
