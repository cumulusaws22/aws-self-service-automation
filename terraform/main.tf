
locals {
  account_valid = data.aws_caller_identity.current.account_id == var.aws_account_id

  create_ec2 = local.account_valid && var.ec2.enabled && (
    var.resource_selection == "all" ||
    var.resource_selection == "ec2"
  )

  create_s3 = local.account_valid && var.s3.enabled && (
    var.resource_selection == "all" ||
    var.resource_selection == "s3"
  )

  create_iam = local.account_valid && var.iam.enabled && (
    var.resource_selection == "all" ||
    var.resource_selection == "iam"
  )
}

resource "aws_instance" "ec2" {
  count = local.create_ec2 ? 1 : 0

  ami                    = var.ec2.ami_id
  instance_type          = var.ec2.instance_type
  subnet_id              = var.ec2.subnet_id
  vpc_security_group_ids = var.ec2.security_group_ids

  tags = {
    Name        = var.ec2.instance_name
    Environment = var.environment
    ManagedBy   = "GitHubActions"
    Backup      = var.ec2.backup_config ? "Enabled" : "Disabled"
    Patching    = var.ec2.patching_config ? "Enabled" : "Disabled"
  }
}

resource "aws_s3_bucket" "bucket" {
  count = local.create_s3 ? 1 : 0

  bucket = var.s3.bucket_name

  tags = {
    Environment = var.environment
    ManagedBy   = "GitHubActions"
  }
}

resource "aws_s3_bucket_versioning" "versioning" {
  count = local.create_s3 && var.s3.versioning ? 1 : 0

  bucket = aws_s3_bucket.bucket[0].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
  count = local.create_s3 && var.s3.encryption ? 1 : 0

  bucket = aws_s3_bucket.bucket[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "block" {
  count = local.create_s3 ? 1 : 0

  bucket = aws_s3_bucket.bucket[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_role" "role" {
  count = local.create_iam ? 1 : 0

  name = var.iam.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = local.create_iam ? toset(var.iam.managed_policy_arns) : toset([])

  role       = aws_iam_role.role[0].name
  policy_arn = each.value
}
