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

# Minimal self-contained networking for the example only - not composed from
# other catalog modules, so this stays runnable on its own.
resource "aws_vpc" "this" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Example = "BasicPostgres"
  }
}

resource "aws_subnet" "a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-west-1a"

  tags = {
    Example = "BasicPostgres"
  }
}

resource "aws_subnet" "b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-west-1b"

  tags = {
    Example = "BasicPostgres"
  }
}

resource "aws_security_group" "db" {
  name_prefix = "basic-postgres-example-"
  vpc_id      = aws_vpc.this.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Example = "BasicPostgres"
  }
}

module "db" {
  source = "../.."

  identifier     = "basic-postgres-example"
  engine         = "postgres"
  engine_version = "16.4"
  instance_class = "db.t3.micro"

  username = "dbadmin"
  # No password set: this module generates one via random_password and
  # surfaces it through the sensitive `generated_password` output. Retrieve it
  # with `terraform output -raw generated_password` and move it straight into
  # a secrets manager (e.g. this catalog's aws-secrets-manager-module) - never
  # commit it to a literal here or anywhere else.

  subnet_ids             = [aws_subnet.a.id, aws_subnet.b.id]
  vpc_security_group_ids = [aws_security_group.db.id]
  skip_final_snapshot    = true # convenient for a throwaway example, risky in production
  deletion_protection    = false

  tags = {
    Example = "BasicPostgres"
  }
}

output "instance_endpoint" {
  value = module.db.instance_endpoint
}

output "generated_password" {
  value     = module.db.generated_password
  sensitive = true
}
