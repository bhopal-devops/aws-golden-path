terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "account_name" {
  type = string
}

variable "cost_center" {
  type = string
}

variable "monthly_budget_usd" {
  type    = string
  default = "10"
}

variable "alert_email" {
  type = string
}

# 1. FinOps Guardrail: Monthly Budget Alert
resource "aws_budgets_budget" "monthly_guardrail" {
  name         = "${var.account_name}-monthly-budget"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }
}

# 2. Security & FinOps Default: Encrypted, Private, Versioned S3 Audit Bucket
resource "aws_s3_bucket" "ops_artifacts" {
  #checkov:skip=CKV_AWS_145:FinOps - SSE-S3 (AES256) used in sandbox to avoid KMS CMK monthly cost
  #checkov:skip=CKV_AWS_144:FinOps - Cross-region replication not required for non-DR sandbox artifacts
  #checkov:skip=CKV_AWS_18:Scope - Dedicated access logging bucket omitted for lightweight sandbox baseline
  #checkov:skip=CKV2_AWS_62:Scope - No event-driven consumer required for sandbox ops artifacts
  bucket_prefix = "${var.account_name}-ops-"
}

resource "aws_s3_bucket_public_access_block" "ops_artifacts" {
  bucket                  = aws_s3_bucket.ops_artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ops_artifacts" {
  bucket = aws_s3_bucket.ops_artifacts.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "ops_artifacts" {
  bucket = aws_s3_bucket.ops_artifacts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "ops_artifacts" {
  bucket = aws_s3_bucket.ops_artifacts.id

  rule {
    id     = "finops-expire-old-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# 3. Machine-Identity Default: Short-Lived Role (No Static Keys)
resource "aws_iam_role" "platform_readonly" {
  name = "${var.account_name}-platform-readonly"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
      Action    = "sts:AssumeRole"
      Condition = {
        Bool = { "aws:MultiFactorAuthPresent" = "true" }
      }
    }]
  })
}

data "aws_caller_identity" "current" {}