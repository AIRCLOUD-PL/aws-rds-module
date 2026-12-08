/**
 * # AWS RDS Module
 *
 * Single-instance Amazon RDS database (`aws_db_instance`) with a secure-by-default
 * posture: encrypted storage, deletion protection, and a master password that is
 * never a plain literal anywhere in this module or its examples.
 *
 * This module provisions classic single-instance RDS only. Aurora is a different
 * resource family (`aws_rds_cluster` / `aws_rds_cluster_instance`) and is out of
 * scope for v1.0.0.
 *
 * ## Password handling
 *
 * When the caller supplies `var.password`, it is used as-is. When `var.password`
 * is left at its default (`null`), this module generates a random master
 * password via `random_password.master` and uses that instead. The generated
 * value is never written to a literal anywhere - it only exists as provider
 * state and the `generated_password` output. Retrieve it with
 * `terraform output -raw generated_password` and hand it to a secrets manager
 * (e.g. this catalog's `aws-secrets-manager-module`) immediately; do not leave
 * it unmanaged in a shell history or CI log.
 */

locals {
  generated_password = var.password == null ? try(random_password.master[0].result, "") : ""
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnet-group"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

# Generated only when the caller does not supply var.password. Character set
# excludes "/", "@", """ and spaces, which RDS rejects in master passwords for
# all supported engines.
resource "random_password" "master" {
  count = var.password == null ? 1 : 0

  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_db_instance" "this" {
  identifier = var.identifier

  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage_gb
  storage_type      = var.storage_type
  storage_encrypted = var.storage_encrypted

  username = var.username
  password = coalesce(var.password, try(random_password.master[0].result, null))

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.vpc_security_group_ids

  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot

  tags = var.tags
}
