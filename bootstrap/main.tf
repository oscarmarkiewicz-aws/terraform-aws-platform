terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "eu-west-3"
  profile = "default"

  default_tags {
    tags = {
      Project   = "terraform-aws-platform"
      ManagedBy = "terraform"
    }
  }
}

# Account ID makes the bucket name unique without hardcoding it
data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "state" {
  bucket = "tf-platform-state-${data.aws_caller_identity.current.account_id}"

  # Protects the state bucket from an accidental terraform destroy
  lifecycle {
    prevent_destroy = true
  }
}

# Keeps every previous version of the state file
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# SSE-S3 encryption at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# The state bucket must never be public
resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}