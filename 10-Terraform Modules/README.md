# 10 - Terraform Modules (Basic)

## What You Learn
- Organize infrastructure into reusable modules
- Call modules from a root configuration
- Pass variables into modules and get outputs back

---

## Project Structure

```
10-Terraform Modules/
├── provider.tf       ← Terraform settings, backend, and provider
├── variables.tf      ← Root-level variable declarations with defaults
├── main.tf           ← Root config — calls all modules
├── output.tf         ← Root outputs from module results
├── ec2/
│   ├── main.tf       ← EC2 resource
│   ├── variables.tf  ← EC2 module inputs
│   └── output.tf     ← EC2 module outputs
├── s3/
│   ├── main.tf       ← S3 bucket resource
│   ├── variables.tf  ← S3 module inputs
│   └── outputs.tf    ← S3 module outputs
└── vpc/
    ├── main.tf       ← VPC resource
    ├── variables.tf  ← VPC module inputs
    └── output.tf     ← VPC module outputs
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
    key            = "10-modules/terraform.tfstate"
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
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
  default     = "landmark-vpc"
}

variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
  default     = "landmark-app-bucket-2024"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "ec2_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "landmark-server"
}
```

### `main.tf`

```hcl
module "vpc" {
  source         = "./vpc"
  vpc_name       = var.vpc_name
  vpc_cidr_block = var.vpc_cidr_block
}

module "mys3" {
  source      = "./s3"
  bucket_name = var.bucket_name
}

module "prod-instance" {
  source        = "./ec2"
  ami_id        = var.ami_id
  ec2_name      = var.ec2_name
  instance_type = var.instance_type
}
```

### `output.tf`

```hcl
output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

output "s3bucket_arn" {
  description = "ARN of the created S3 bucket"
  value       = module.mys3.s3arn
}

output "instance_id" {
  description = "Public IP of the EC2 instance"
  value       = module.prod-instance.publicip
}
```

---

## Module Files

### `ec2/variables.tf`

```hcl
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

### `vpc/variables.tf`

```hcl
variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "vpc_name" {
  description = "Name tag for the VPC"
  type        = string
}
```

### `s3/variables.tf`

```hcl
variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
}
```

---

## Run

```bash
terraform init    # Downloads module dependencies
terraform plan
terraform apply
terraform destroy
```

---

## Why Use Modules

| Benefit | Description |
|---------|-------------|
| Reusability | Write once, call from multiple root configs |
| Organisation | Clean separation — VPC, EC2, S3 each in their own folder |
| Consistency | Same module = same standards across all environments |
| Collaboration | Teams own and maintain their own modules |
