# 11 - Terraform Modules Advanced (Multi-Environment)

## What You Learn
- Use modules with different tfvars per environment
- Deploy the same infrastructure to dev, test, and prod
- Combine modules + tfvars for a production-grade project structure

---

## Project Structure

```
11-Terraform Modules Advanced/
├── provider.tf                  ← Terraform settings, backend, and provider
├── variables.tf                 ← Variable declarations (no defaults)
├── main.tf                      ← Root config — calls all modules
├── modules/
│   ├── ec2/                     ← EC2 module
│   ├── s3/                      ← S3 module
│   └── vpc/                     ← VPC module
└── variable-values/
    ├── dev.tfvars               ← Dev environment values
    ├── test.tfvars              ← Test environment values
    └── prod.tfvars              ← Prod environment values
```

---

## Files

### `provider.tf`

```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "landmark-terraform-state"
    key            = "11-modules-advanced/terraform.tfstate"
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
```

### `variables.tf`

```hcl
variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
}

variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ec2_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}
```

### `variable-values/dev.tfvars`

```hcl
vpc_cidr_block = "10.0.0.0/16"
vpc_name       = "dev-vpc"
bucket_name    = "landmark-dev-bucket-2024"
ami_id         = "ami-0c02fb55956c7d316"
instance_type  = "t2.micro"
ec2_name       = "dev-server"
```

### `variable-values/test.tfvars`

```hcl
vpc_cidr_block = "10.1.0.0/16"
vpc_name       = "test-vpc"
bucket_name    = "landmark-test-bucket-2024"
ami_id         = "ami-0c02fb55956c7d316"
instance_type  = "t2.micro"
ec2_name       = "test-server"
```

### `variable-values/prod.tfvars`

```hcl
vpc_cidr_block = "10.2.0.0/16"
vpc_name       = "prod-vpc"
bucket_name    = "landmark-prod-bucket-2024"
ami_id         = "ami-0c02fb55956c7d316"
instance_type  = "t3.medium"
ec2_name       = "prod-server"
```

---

## Run

```bash
terraform init

# Deploy to dev
terraform plan  -var-file="variable-values/dev.tfvars"
terraform apply -var-file="variable-values/dev.tfvars"

# Deploy to test
terraform plan  -var-file="variable-values/test.tfvars"
terraform apply -var-file="variable-values/test.tfvars"

# Deploy to prod
terraform plan  -var-file="variable-values/prod.tfvars"
terraform apply -var-file="variable-values/prod.tfvars"

# Destroy
terraform destroy -var-file="variable-values/dev.tfvars"
```

---

## Key Concept

Same Terraform code, different values per environment. The modules never change — only the `.tfvars` file changes.

```
modules/vpc  ←── dev.tfvars   (10.0.0.0/16, t2.micro)
modules/ec2  ←── test.tfvars  (10.1.0.0/16, t2.micro)
modules/s3   ←── prod.tfvars  (10.2.0.0/16, t3.medium)
```

---

## Modules vs tfvars vs Workspaces

| Approach | State Separation | Best For |
|----------|:----------------:|----------|
| tfvars only | ❌ shared state | Simple single-account projects |
| Modules + tfvars | ❌ shared state | Organised code, same account |
| Modules + tfvars + separate backends | ✅ isolated | Production multi-account setups |
| Workspaces | ✅ per workspace | Same account, quick env switching |
