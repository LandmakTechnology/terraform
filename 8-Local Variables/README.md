# 8 - Local Variables

## What You Learn
- Use the `locals` block for computed or repeated values
- Reduce duplication by defining tag sets once and reusing them
- Understand the difference between `variable` (input) and `locals` (internal)

---

## Project Structure

```
8-Local Variables/
├── provider.tf     ← Terraform settings, backend, and provider
├── variables.tf    ← Input variables (ami, instance type)
└── main.tf         ← locals block + resources using local.<name>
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
    key            = "8-local-variables/terraform.tfstate"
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
```

### `main.tf`

```hcl
locals {
  # Define tag sets once — reuse across multiple resources
  prod_tags = {
    Name      = "prod-server"
    Project   = "landmark-project"
    Team      = "devops"
    Env       = "production"
    ManagedBy = "terraform"
  }

  dev_tags = {
    Name      = "dev-server"
    Project   = "landmark-project"
    Team      = "devops"
    Env       = "development"
    ManagedBy = "terraform"
  }
}

resource "aws_instance" "prod" {
  ami           = var.ami_id
  instance_type = var.instance_type
  tags          = local.prod_tags
}

resource "aws_instance" "dev" {
  ami           = var.ami_id
  instance_type = var.instance_type
  tags          = local.dev_tags
}
```

---

## Run

```bash
terraform init
terraform plan
terraform apply
terraform destroy
```

---

## variable vs locals

| | `variable` | `locals` |
|-|-----------|----------|
| Purpose | Input from user or tfvars | Internal computed/repeated values |
| Syntax | `var.name` | `local.name` |
| Override at runtime | ✅ yes | ❌ no |
| Use for | Reusable inputs | DRY — avoid repeating the same value |

### More locals examples

```hcl
locals {
  # Build a name from multiple variables
  full_name = "${var.project}-${var.env}-server"

  # Compute a value
  is_prod = var.env == "prod"

  # Common tags merged with resource-specific tags
  common_tags = {
    Project   = "landmark"
    ManagedBy = "terraform"
    Owner     = "devops-team"
  }
}

resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = merge(local.common_tags, {
    Name = local.full_name
    Env  = var.env
  })
}
```
