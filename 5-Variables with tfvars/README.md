# 5 - Variables with tfvars Files

## What You Learn
- Use `.tfvars` files to supply variable values per environment
- Keep variable declarations separate from their values
- Deploy the same infrastructure to dev and prod with different values

---

## Project Structure

```
5-Variables with tfvars/
├── provider.tf              ← Terraform settings, backend, and provider
├── variables.tf             ← Variable declarations (no defaults)
├── main.tf                  ← EC2 resource using variables
└── variables/
    ├── dev.tfvars           ← Values for dev environment
    └── prod.tfvars          ← Values for prod environment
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
```

### `variables.tf`

```hcl
variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_count" {
  description = "Number of EC2 instances to launch"
  type        = number
  default     = 1
}

variable "instance_name" {
  description = "Base name tag for the EC2 instances"
  type        = string
}
```

### `main.tf`

```hcl
resource "aws_instance" "server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  count         = var.instance_count

  tags = {
    Name = "${var.instance_name}-${count.index + 1}"
  }
}
```

### `variables/dev.tfvars`

```hcl
aws_region     = "us-east-1"
instance_type  = "t2.micro"
ami_id         = "ami-0c02fb55956c7d316"
instance_count = 1
instance_name  = "dev-server"
```

### `variables/prod.tfvars`

```hcl
aws_region     = "us-east-1"
instance_type  = "t3.medium"
ami_id         = "ami-0c02fb55956c7d316"
instance_count = 2
instance_name  = "prod-server"
```

---

## Run

```bash
terraform init

# Deploy to dev
terraform plan  -var-file="variables/dev.tfvars"
terraform apply -var-file="variables/dev.tfvars"

# Deploy to prod
terraform plan  -var-file="variables/prod.tfvars"
terraform apply -var-file="variables/prod.tfvars"

# Destroy
terraform destroy -var-file="variables/dev.tfvars"
```

---

## Auto-loaded tfvars

| File | Auto-loaded? |
|------|:------------:|
| `terraform.tfvars` | ✅ |
| `*.auto.tfvars` | ✅ |
| `variables/dev.tfvars` | ❌ — must use `-var-file` |

---

## Why Use tfvars

- Same Terraform code for all environments
- Environment-specific values in separate files
- Easy to add new environments — just create a new `.tfvars` file
- Never edit the `.tf` files when switching environments
