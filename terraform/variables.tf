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
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "key_pair_name" {
  type = string
}

variable "storage_size" {
  type = number
}

variable "iam_profile_name" {
  type = string
}

variable "security_group_ids" {
  type = list(string)
}

variable "ec2_backup_config" {
  type = string
}

variable "ec2_patching_config" {
  type = string
}

variable "environment" {
  type = string
}

variable "resource_selection" {
  type = string
}
