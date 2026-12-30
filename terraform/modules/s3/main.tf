
resource "aws_s3_bucket" "standard_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
    ManagedBy   = "GitHubActions"
  }
}

# Enable Versioning
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.standard_bucket.id

  versioning_configuration {
    status = var.versioning
  }
}

#   

# Block Public Access
resource "aws_s3_bucket_public_access_block" "standard" {
  bucket = aws_s3_bucket.standard_bucket.id

  block_public_acls       = var.block_public_access
  block_public_policy     = var.block_public_access
  ignore_public_acls      = var.block_public_access
  restrict_public_buckets = var.block_public_access
}

# Dynamic Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {

  bucket = aws_s3_bucket.standard_bucket.id

  rule {
    apply_server_side_encryption_by_default {

      sse_algorithm = (
        var.encryption != "" ? "aws:kms" : "AES256"
      )

      kms_master_key_id = (
        var.encryption != "" ? var.encryption : null
      )
    }

    bucket_key_enabled = var.encryption != "" ? true : null
  }
}