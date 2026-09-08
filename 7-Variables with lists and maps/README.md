# 7 - Variables with Lists and Maps

## What You Learn
- Use `list` type variables — ordered, accessed by index
- Use `map` type variables — key-value pairs, accessed by key
- When to use a list vs a map

---

## Project Structure

```
7-Variables with lists and maps/
├── provider.tf     ← Terraform settings, backend, and provider
├── variables.tf    ← List and map variable declarations
└── main.tf         ← Resources using list index and map key lookups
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
    key            = "7-lists-maps/terraform.tfstate"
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
variable "instance_names" {
  description = "List of instance name tags"
  type        = list(string)
  default     = ["prod-server", "dev-server", "test-server"]
}

variable "instance_types" {
  description = "List of instance types — access by index [0], [1], [2]"
  type        = list(string)
  default     = ["t3.medium", "t2.micro", "t2.small"]
}

variable "ami_ids" {
  description = "Map of OS name to AMI ID — access by key e.g. var.ami_ids[\"linux\"]"
  type        = map(string)
  default = {
    linux  = "ami-0c02fb55956c7d316"   # Amazon Linux 2
    ubuntu = "ami-0261755bbcb8c4a84"   # Ubuntu 22.04
  }
}
```

### `main.tf`

```hcl
# List access:  var.list[index]   — index starts at 0
# Map access:   var.map["key"]

resource "aws_instance" "prod" {
  ami           = var.ami_ids["linux"]      # map lookup by key
  instance_type = var.instance_types[0]     # index 0 = "t3.medium"

  tags = {
    Name = var.instance_names[0]            # "prod-server"
  }
}

resource "aws_instance" "dev" {
  ami           = var.ami_ids["ubuntu"]     # map lookup by key
  instance_type = var.instance_types[1]     # index 1 = "t2.micro"

  tags = {
    Name = var.instance_names[1]            # "dev-server"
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

---

## List vs Map

| Type | Access | Best For |
|------|--------|----------|
| `list` | `var.list[0]`, `var.list[1]` | Ordered values of the same kind |
| `map` | `var.map["key"]` | Named lookups — AMI per OS, size per env |

### List example
```hcl
# Good for: multiple values of the same thing
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

# Usage
az = var.availability_zones[0]   # "us-east-1a"
```

### Map example
```hcl
# Good for: looking up a value by a meaningful name
variable "instance_type_per_env" {
  type = map(string)
  default = {
    dev  = "t2.micro"
    test = "t2.small"
    prod = "t3.medium"
  }
}

# Usage
instance_type = var.instance_type_per_env["prod"]   # "t3.medium"
```
