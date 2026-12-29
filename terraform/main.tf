
# locals {
#     create_ec2 = (
#         var.resource_selection == "all" ||
#         var.resource_selection == "ec2"
#   )

#     create_s3 = (
#         var.resource_selection == "all" ||
#         var.resource_selection == "s3"
#   )
# }

locals {
  create_ec2 = contains(["ec2", "all"], var.resource_selection)
  create_s3  = contains(["s3", "all"], var.resource_selection)
  #create_iam = contains(["iam", "all"], var.resource_selection)
}

resource "aws_instance" "ec2" {
  count = local.create_ec2 ? 1 : 0

  ami                    = data.aws_ami.selected.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  #availability_zone      = var.availability_zone
  vpc_security_group_ids = var.security_group_ids

  tags = {
    Name        = var.instance_name
    Environment = var.environment
    ManagedBy   = "GitHubActions"
    Backup      = var.backup_config
    Patching    = var.patching_config
  }
}

#####################################################
# S3 Bucket Creation
##########################################################

module "s3" {
  source = "./modules/s3"

  count = local.create_s3 ? 1 : 0

  s3_bucket_name = var.s3_bucket_name
  environment    = var.environment
#   encryption     = var.s3.encryption
  versioning          = var.versioning
  block_public_access = var.block_public_access
}


# resource "aws_s3_bucket" "bucket" {
#   count = local.create_s3 ? 1 : 0

#   bucket = var.s3_bucket_name

#   tags = {
#     Environment = var.environment
#     ManagedBy   = "GitHubActions"
#   }
# }

# resource "aws_s3_bucket_versioning" "versioning" {
#   count = local.create_s3 && var.s3.versioning == "yes" ? 1 : 0

#   bucket = aws_s3_bucket.bucket[0].id

#   versioning_configuration {
#     status = "Enabled"
#   }
# }

# resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
#   count = local.create_s3 && var.s3.encryption == "yes" ? 1 : 0

#   bucket = aws_s3_bucket.bucket[0].id

#   rule {
#     apply_server_side_encryption_by_default {
#       sse_algorithm = "AES256"
#     }
#   }
# }

# resource "aws_s3_bucket_public_access_block" "block" {
#   count = local.create_s3 ? 1 : 0

#   bucket = aws_s3_bucket.bucket[0].id

#   block_public_acls       = true
#   block_public_policy     = true
#   ignore_public_acls      = true
#   restrict_public_buckets = true
# }