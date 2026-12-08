variable "identifier" {
  description = "Identifier of the RDS instance (aws_db_instance.identifier)."
  type        = string
}

variable "engine" {
  description = "Database engine for the instance. One of: postgres, mysql, mariadb."
  type        = string

  validation {
    condition     = contains(["postgres", "mysql", "mariadb"], var.engine)
    error_message = "engine must be one of: postgres, mysql, mariadb."
  }
}

variable "engine_version" {
  description = "Engine version, e.g. \"16.4\" for postgres or \"8.0\" for mysql."
  type        = string
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage_gb" {
  description = "Allocated storage in GiB."
  type        = number
  default     = 20
}

variable "storage_type" {
  description = "Storage type for the instance (e.g. gp3, gp2, io1)."
  type        = string
  default     = "gp3"
}

variable "storage_encrypted" {
  description = "Whether to encrypt the underlying storage at rest."
  type        = bool
  default     = true
}

variable "username" {
  description = "Master username for the database."
  type        = string
}

variable "password" {
  description = "Master password for the database. When null (the default), a random password is generated via the random_password resource and surfaced through the generated_password output - never hardcode a password here or in any example. Retrieve the generated value with `terraform output` and store it in a secrets manager (e.g. this catalog's aws-secrets-manager-module); do not leave it unmanaged."
  type        = string
  default     = null
  sensitive   = true
}

variable "subnet_ids" {
  description = "Subnet IDs used to build the DB subnet group this module creates (aws_db_subnet_group). This module does not create the VPC or subnets themselves."
  type        = list(string)
}

variable "vpc_security_group_ids" {
  description = "Existing security group IDs attached to the instance. This module does not create security groups - supply IDs from a security-group module or inline resources."
  type        = list(string)
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment for high availability."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection on the instance. Defaults to true, consistent with the other database-like modules in this catalog; set to false deliberately for throwaway environments."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip taking a final snapshot when the instance is deleted. true is convenient for throwaway/example environments (faster, no leftover snapshot) but risky for production, where a final snapshot is usually the last recovery point - keep this false for anything that matters."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to the instance and subnet group."
  type        = map(string)
  default     = {}
}
