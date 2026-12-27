provider "aws" {
  region = var.aws_region
}

terraform {
  required_version = ">= 1.5.0"
    backend "s3" {
    bucket  = "company-terraform-state"
    key     = "${var.aws_account_id}/${var.environment}/infrastructure.tfstate"
    region  = "${var.aws_region}"
    encrypt = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}