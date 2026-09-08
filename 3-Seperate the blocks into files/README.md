# 3 - Separate Blocks into Files

## What You Learn
- Terraform project structure best practice
- Split provider, backend, and resources into separate files
- Terraform automatically merges all `.tf` files in a directory

---

## Project Structure

```
3-Seperate the blocks into files/
├── provider.tf     ← Terraform settings, backend, and provider
└── main.tf         ← EC2 resource
```

Terraform reads all `.tf` files in the working directory and merges them. The file names don't matter — splitting is purely for readability.

---

## Standard File Conventions

| File | Purpose |
|------|---------|
| `provider.tf` | Terraform block, required providers, backend, provider config |
| `main.tf` | Core resources |
| `variables.tf` | Input variable declarations |
| `outputs.tf` | Output value declarations |
| `locals.tf` | Local computed values |
| `data.tf` | Data source lookups |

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
    key            = "3-separate-files/terraform.tfstate"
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

### `main.tf`

```hcl
resource "aws_instance" "web-server" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"

  tags = {
    Name = "web-server"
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
