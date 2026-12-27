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

variable "ec2" {
  type = any
}

variable "s3" {
  type = any
}

variable "iam" {
  type = any
}

variable "ec2_backup_config" {
  type = bool
}

variable "ec2_patching_config" {
  type = bool
}