#####################################################
# S3 Bucket Creation
##########################################################

locals {
  create_s3  = contains(["s3", "all"], var.resource_selection)
}

module "s3" {
  source = "../modules/s3"

  count = local.create_s3 ? 1 : 0

  s3_bucket_name = var.s3_bucket_name
  environment    = var.environment
#   encryption     = var.s3.encryption
  versioning          = var.versioning
  block_public_access = var.block_public_access
}