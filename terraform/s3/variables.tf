variable "aws_account_id" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "environment" {
  type = string
}

variable "resource_selection" {
  type = string
}

variable "bucket_name" {
  description = "S3 bucket name"
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name)) &&
      !strcontains(var.bucket_name, "..") &&
      !can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", var.bucket_name)) &&
      !can(regex("^(xn--|sthree-|amzn-s3-demo-)", var.bucket_name)) &&
      !can(regex("(-s3alias|--ol-s3|\\.mrap|--x-s3|--table-s3)$", var.bucket_name))
    )

    error_message = "Invalid S3 bucket name. Check AWS S3 general purpose bucket naming rules."
  }
}

variable "versioning" {
  type = string
}

# variable "encryption" {
#   type = string
#   default = null
# }

variable "block_public_access" {
  type = string
}

variable "encryption" {
  description = "KMS key ARN. Leave empty for SSE-S3 encryption."
  type        = string
  default     = ""

  validation {
    condition = (
      var.encryption == "" ||
      can(regex(
        "^arn:[a-z0-9-]+:kms:[a-z0-9-]+:[0-9]{12}:key/[0-9a-fA-F-]+$",
        var.encryption
      ))
    )

    error_message = "Provide a valid KMS key ARN or leave the value empty."
  }
}