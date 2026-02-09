terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  backend "s3" {
    bucket         = "terraform-state-rds-upgrade-alerts-20260209172005692100000001"
    key            = "rds-upgrade-alerts/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-locks-rds-alerts"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}