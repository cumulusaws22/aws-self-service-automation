variable "aws_account_id" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "availability_zone" {
  type = string
  default = null
}

variable "operating_system" {
  description = "Operating system selected from GitHub Actions"
  type        = string

  validation {
    condition = contains([
      "Amazon Linux 2023",
      "Ubuntu 24.04",
      "Red Hat Enterprise Linux 10",
      "Windows Server 2025"
    ], var.operating_system)

    error_message = "Unsupported operating system selected."
  }
}

variable "instance_type" {
  type = string
}

variable "instance_name" {
  type = string
  default = null
}

variable "key_pair_name" {
  type = string
  default = null
}

variable "storage_size" {
  type = number
}

variable "iam_profile_name" {
  type = string
  default = null
}

variable "security_group_ids" {
  type = list(string)
}

variable "backup_config" {
  type = string
  default = null
}

variable "patching_config" {
  type = string
  default = null
}

variable "environment" {
  type = string
}

variable "resource_selection" {
  type = string
}

variable "s3" {
  type = any
}

variable "s3_bucket_name" {
  description = "S3 bucket name"
  type        = string

  validation {
    condition = (
      length(var.s3_bucket_name) >= 3 &&
      length(var.s3_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.s3_bucket_name)) &&
      !strcontains(var.s3_bucket_name, "..") &&
      !can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", var.s3_bucket_name)) &&
      !can(regex("^(xn--|sthree-|amzn-s3-demo-)", var.s3_bucket_name)) &&
      !can(regex("(-s3alias|--ol-s3|\\.mrap|--x-s3|--table-s3)$", var.s3_bucket_name))
    )

    error_message = "Invalid S3 bucket name. Check AWS S3 general purpose bucket naming rules."
  }
}

variable "versioning" {
  type = string
}

# variable "encryption" {
#   type = string
# }

variable "block_public_access" {
  type = string
}