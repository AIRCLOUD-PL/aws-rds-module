terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

# Caller-supplied master password. No default is set here on purpose: this
# keeps the example free of anything that looks like a real or placeholder
# secret literal. `terraform validate` does not require variable values (it
# only needs to type-check), so this validates cleanly with no default. Supply
# a real value via `-var`, a `terraform.tfvars` file (gitignored), or your CI
# secret store when actually planning/applying this example.
variable "db_password" {
  description = "Master password for the MySQL instance. Supply via -var, a gitignored terraform.tfvars, or a CI secret - never hardcode it."
  type        = string
  sensitive   = true
}

resource "aws_vpc" "this" {
  cidr_block = "10.1.0.0/16"

  tags = {
    Example = "CompleteMysql"
  }
}

resource "aws_subnet" "a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.1.1.0/24"
  availability_zone = "eu-west-1a"

  tags = {
    Example = "CompleteMysql"
  }
}

resource "aws_subnet" "b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.1.2.0/24"
  availability_zone = "eu-west-1b"

  tags = {
    Example = "CompleteMysql"
  }
}

resource "aws_security_group" "db" {
  name_prefix = "complete-mysql-example-"
  vpc_id      = aws_vpc.this.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Example = "CompleteMysql"
  }
}

module "db" {
  source = "../.."

  identifier     = "complete-mysql-example"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.small"

  allocated_storage_gb = 50
  storage_type         = "gp3"
  storage_encrypted    = true

  username = "dbadmin"
  password = var.db_password

  subnet_ids             = [aws_subnet.a.id, aws_subnet.b.id]
  vpc_security_group_ids = [aws_security_group.db.id]

  multi_az                = true
  backup_retention_period = 14
  deletion_protection     = true
  skip_final_snapshot     = false

  tags = {
    Example     = "CompleteMysql"
    Environment = "production"
  }
}

output "instance_endpoint" {
  value = module.db.instance_endpoint
}

output "instance_arn" {
  value = module.db.instance_arn
}
