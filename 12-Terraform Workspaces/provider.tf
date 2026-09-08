terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Workspaces automatically scope state under the workspace name:
  # s3://landmark-terraform-state/12-workspaces/env:/dev/terraform.tfstate
  # s3://landmark-terraform-state/12-workspaces/env:/prod/terraform.tfstate
  backend "s3" {
    bucket         = "landmark-terraform-state"
    key            = "12-workspaces/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"
    encrypt        = true
    profile        = "default"
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "default"
}
