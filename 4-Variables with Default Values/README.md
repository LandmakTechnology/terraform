# 4 - Variables with Default Values

## What You Learn
- Declare variables using the `variable` block
- Set default values so variables are optional at runtime
- Reference variables with `var.<name>`
- Override defaults from the command line

---

## Project Structure

```
4-Variables with Default Values/
├── provider.tf     ← Terraform settings, backend, and provider
├── variables.tf    ← Variable declarations with defaults
└── main.tf         ← EC2 resource using variables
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
    key            = "4-variables-defaults/terraform.tfstate"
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
  description = "AMI ID for the EC2 instance (Amazon Linux 2, us-east-1)"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "my-terraform-instance"
}
```

### `main.tf`

```hcl
resource "aws_instance" "server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = var.instance_name
  }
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

### Override defaults at runtime

```bash
# Override one variable
terraform apply -var="instance_type=t3.medium"

# Override multiple variables
terraform apply -var="instance_type=t3.medium" -var="instance_name=prod-server"
```

---

## Variable Definition Priority (highest to lowest)

1. `-var` flag on the command line
2. `-var-file` flag
3. `terraform.tfvars` file (auto-loaded)
4. `*.auto.tfvars` files (auto-loaded)
5. `default` value in the variable block
6. Interactive prompt (if no default and no value provided)

---

## Why Use Variables

- Reuse the same config with different values
- Change instance type or name without editing resource blocks
- Pass different values per environment (dev, staging, prod)
