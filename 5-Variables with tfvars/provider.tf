terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # The backend key uses the environment name to keep state files separate
  # e.g. 5-tfvars/dev/terraform.tfstate vs 5-tfvars/prod/terraform.tfstate
  backend "s3" {
    bucket         = "landmark-terraform-state"
    key            = "5-tfvars/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
    profile        = "default"
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "default"
}
