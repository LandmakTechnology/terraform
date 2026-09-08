terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # S3 backend — stores state remotely, DynamoDB prevents concurrent applies
  # Pre-requisite: create the S3 bucket and DynamoDB table first (see README)
  backend "s3" {
    bucket         = "landmark-terraform-state"   # your S3 bucket name
    key            = "1-ec2-basic/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock"             # partition key must be LockID
    encrypt        = true
    profile        = "default"                    # AWS CLI profile to use
  }
}

# profile = "default" uses credentials from ~/.aws/credentials [default]
# Change to a named profile e.g. profile = "dev" if you have multiple accounts
provider "aws" {
  region  = "us-east-1"
  profile = "default"
}
