# 12 - Terraform Workspaces

## What You Learn
- Use workspaces to manage multiple environments with one config
- `terraform.workspace` gives the current workspace name as a string
- Each workspace has its own isolated state file in S3

---

## Project Structure

```
12-Terraform Workspaces/
├── provider.tf     ← Terraform settings, S3 backend, and provider
├── variable.tf     ← Input variables
└── main.tf         ← Resources using terraform.workspace
```

---

## How Workspace State is Stored in S3

When using an S3 backend, each workspace gets its own state path automatically:

```
s3://landmark-terraform-state/12-workspaces/terraform.tfstate          ← default workspace
s3://landmark-terraform-state/12-workspaces/env:/dev/terraform.tfstate  ← dev workspace
s3://landmark-terraform-state/12-workspaces/env:/prod/terraform.tfstate ← prod workspace
```

No extra configuration needed — Terraform handles this automatically.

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
```

### `variable.tf`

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

variable "instance_name" {
  description = "Base name for the EC2 instance"
  type        = string
  default     = "workspace-server"
}

variable "bucket_name" {
  description = "Base name for the S3 bucket"
  type        = string
  default     = "landmark-resources"
}
```

### `main.tf`

```hcl
# terraform.workspace returns the current workspace name: "default", "dev", "prod"

resource "aws_instance" "server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "${var.instance_name}-${terraform.workspace}"
    Env  = terraform.workspace
  }
}

resource "aws_s3_bucket" "storage" {
  bucket = "${var.bucket_name}-${terraform.workspace}"

  tags = {
    Name = "${var.bucket_name}-${terraform.workspace}"
    Env  = terraform.workspace
  }
}
```

---

## Run

```bash
terraform init

# See existing workspaces (* marks the active one)
terraform workspace list

# Create workspaces
terraform workspace new dev
terraform workspace new prod

# Deploy to dev
terraform workspace select dev
terraform apply
# Creates: workspace-server-dev, landmark-resources-dev

# Deploy to prod
terraform workspace select prod
terraform apply
# Creates: workspace-server-prod, landmark-resources-prod

# Check which workspace you are in
terraform workspace show

# Destroy a specific workspace
terraform workspace select dev
terraform destroy
terraform workspace select default
terraform workspace delete dev
```

---

## Workspace vs tfvars

| Approach | State Separation | Config Separation | Best For |
|----------|:----------------:|:-----------------:|----------|
| Workspaces | ✅ per workspace | ❌ same code | Simple projects, same account |
| tfvars + separate backends | ✅ per backend | ✅ per file | Production, different AWS accounts |

---

## Notes

- The `default` workspace always exists and cannot be deleted
- `terraform.workspace` returns the workspace name as a plain string
- Each workspace has completely isolated state — destroying one does not affect others
- Workspace names appear in S3 state paths automatically when using the S3 backend
