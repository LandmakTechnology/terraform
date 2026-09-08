terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # S3 backend — remote state shared across the team
  backend "s3" {
    bucket         = "landmark-terraform-state"
    key            = "2-profiles/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
    profile        = "default"
  }
}

# Terraform automatically reads credentials from ~/.aws/credentials
# Use profile = "default" for the default AWS CLI profile
# Use profile = "dev" or "prod" for named profiles (aws configure --profile dev)
provider "aws" {
  region  = "us-east-1"
  profile = "default"   # change to "dev", "prod", etc. as needed
}
