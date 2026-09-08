# 9 - Variable Outputs

## What You Learn
- Use `output` blocks to display resource attributes after apply
- Retrieve useful info like instance ID, public IP, and ARN
- Use outputs between modules and in scripts

---

## Project Structure

```
9-Variable outputs/
├── provider.tf     ← Terraform settings, backend, and provider
├── variables.tf    ← Input variables
├── main.tf         ← EC2 resource
└── output.tf       ← Output declarations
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
    key            = "9-outputs/terraform.tfstate"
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

variable "instance_name" {
  description = "Name tag for the instance"
  type        = string
  default     = "output-demo-instance"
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

### `output.tf`

```hcl
output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.server.id
}

output "instance_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.server.public_ip
}

output "instance_arn" {
  description = "The ARN of the EC2 instance"
  value       = aws_instance.server.arn
}
```

---

## Run

```bash
terraform init
terraform plan
terraform apply
```

After apply you will see:
```
Outputs:

instance_arn       = "arn:aws:ec2:us-east-1:123456789012:instance/i-0abc123def456789"
instance_id        = "i-0abc123def456789"
instance_public_ip = "54.123.45.67"
```

### View outputs at any time

```bash
# Show all outputs
terraform output

# Show a specific output value (raw, no quotes — useful in scripts)
terraform output -raw instance_public_ip

# Show in JSON format
terraform output -json
```

---

## Common Output Attributes

| Resource | Attribute | Description |
|----------|-----------|-------------|
| `aws_instance` | `.id` | Instance ID (i-xxxxxxxxx) |
| `aws_instance` | `.public_ip` | Public IP address |
| `aws_instance` | `.private_ip` | Private IP address |
| `aws_instance` | `.arn` | Amazon Resource Name |
| `aws_vpc` | `.id` | VPC ID |
| `aws_s3_bucket` | `.arn` | Bucket ARN |
| `aws_s3_bucket` | `.bucket` | Bucket name |
| `aws_lb` | `.dns_name` | Load balancer DNS name |

---

## Sensitive Outputs

Mark outputs as sensitive to hide them from terminal output:

```hcl
output "db_password" {
  description = "Database password"
  value       = aws_db_instance.main.password
  sensitive   = true   # value shown as <sensitive> in terminal
}
```

---

## Why Use Outputs

- Display important info after deployment
- Pass values between modules (`module.vpc.vpc_id`)
- Use in shell scripts: `IP=$(terraform output -raw instance_public_ip)`
