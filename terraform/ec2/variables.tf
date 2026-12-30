variable "aws_account_id" {
  description = "AWS Account ID for the target account where resources will be provisioned"
  type = string
  default = null
}

variable "aws_region" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "environment" {
  type = string
}

variable "resource_selection" {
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

variable "root_volume_size" {
  type = number
}

variable "root_volume_type" {
  type = string
  default = "gp3"
}

# variable "iam_profile_name" {
#   type = string
#   default = null
# }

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