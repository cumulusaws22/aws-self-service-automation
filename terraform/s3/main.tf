#####################################################
# S3 Bucket Creation
##########################################################

locals {
  create_s3  = contains(["s3", "all"], var.resource_selection)
}

module "s3" {
  source = "../modules/s3"

  count = local.create_s3 ? 1 : 0

  bucket_name         = var.bucket_name
  environment         = var.environment
  versioning          = var.versioning
  encryption          = var.encryption
  block_public_access = var.block_public_access

}