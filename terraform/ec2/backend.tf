provider "aws" {
  region = var.aws_region
}

terraform {
  required_version = ">= 1.17.3"
    backend "s3" {
    # bucket  = "company-terraform-state-${var.aws_account_id}"
    # key     = "${var.environment}/${var.resource_selection}/${var.instance_name}.tfstate"
    # region  = "${var.aws_region}"
    # encrypt = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}