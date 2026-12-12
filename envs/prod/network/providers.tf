terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "eu-west-3"
  profile = "default"

  default_tags {
    tags = {
      Project     = "terraform-aws-platform"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}