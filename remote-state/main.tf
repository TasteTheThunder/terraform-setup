# -------------------------------------------------------------------
# TERRAFORM SETTINGS
# -------------------------------------------------------------------

terraform {
  required_version = ">= 1.2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.16"
    }
  }
}

# -------------------------------------------------------------------
# AWS PROVIDER
# -------------------------------------------------------------------

provider "aws" {
  region = "ap-south-1"
}

# -------------------------------------------------------------------
# GET AWS ACCOUNT ID
# -------------------------------------------------------------------

data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
}

# -------------------------------------------------------------------
# CREATE S3 BUCKET FOR TERRAFORM STATE
# -------------------------------------------------------------------

resource "aws_s3_bucket" "terraform_state" {

  bucket = "${local.account_id}-terraform-states"

  tags = {
    Name = "Terraform Remote State"
  }
}

# Enable Versioning

resource "aws_s3_bucket_versioning" "versioning" {

  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable Encryption

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {

  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# -------------------------------------------------------------------
# CREATE DYNAMODB TABLE FOR LOCKING
# -------------------------------------------------------------------

resource "aws_dynamodb_table" "terraform_lock" {

  name         = "terraform-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {

    name = "LockID"
    type = "S"
  }

  tags = {
    Name = "Terraform State Lock"
  }
}
