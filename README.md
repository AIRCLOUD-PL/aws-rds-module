<p align="center">
  <a href="https://aircloud.com.pl"><img src=".github/assets/banner.png" alt="AIRCLOUD: DevOps, cloud and AI engineering" width="100%"></a>
</p>

# aws-rds-module

**AWS RDS Terraform module — parameterised, aws 6.x, CI-validated.**

[![CI](https://github.com/AIRCLOUD-PL/aws-rds-module/actions/workflows/ci.yml/badge.svg)](https://github.com/AIRCLOUD-PL/aws-rds-module/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/AIRCLOUD-PL/aws-rds-module?sort=semver)](https://github.com/AIRCLOUD-PL/aws-rds-module/releases)

Enterprise-standard single-instance Amazon RDS module with a secure-by-default posture out of the box.

## Features

✅ **Single-instance RDS** - provisions a classic `aws_db_instance` (postgres, mysql or mariadb). Aurora is a different resource family and out of scope at v1.0.0.
✅ **Never a hardcoded password** - the master password is generated with `random_password` when the caller does not supply one; it is never written as a plain literal anywhere in this module or its examples.
✅ **Encrypted by default** - `storage_encrypted = true` out of the box.
✅ **Deletion protection on by default** - `deletion_protection = true`, consistent with the other database-like modules in this catalog.
✅ **Bring your own network** - this module creates its own `aws_db_subnet_group` from `subnet_ids` you supply, but does **not** create a VPC, subnets or security groups; pass existing `vpc_security_group_ids` from a security-group module or inline resources.

## Usage

Pin the module to a release tag:

```hcl
module "db" {
  source = "git::https://github.com/AIRCLOUD-PL/aws-rds-module.git?ref=v1.0.0"

  identifier     = "my-app-db"
  engine         = "postgres"
  engine_version = "16.4"

  username = "dbadmin"
  # password left unset: a random master password is generated for you

  subnet_ids              = ["subnet-aaaa", "subnet-bbbb"]
  vpc_security_group_ids  = ["sg-0123456789abcdef0"]
}
```

All inputs and outputs are listed in the generated reference below ([Inputs](#inputs), [Outputs](#outputs)). Worked examples live in [`examples/`](examples/):

- [`examples/basic-postgres`](examples/basic-postgres/main.tf) - minimal PostgreSQL instance with an auto-generated password, self-contained VPC/subnets/security group.
- [`examples/complete-mysql`](examples/complete-mysql/main.tf) - Multi-AZ MySQL instance with explicit backup retention and a caller-supplied password via a `sensitive` variable.

### Retrieving the generated password

When you don't set `password`, retrieve the generated value right after `apply` and move it into a secrets manager immediately - don't leave it sitting only in Terraform state:

```bash
terraform output -raw generated_password
```

Then store it in, for example, this catalog's [`aws-secrets-manager-module`](https://github.com/AIRCLOUD-PL/aws-secrets-manager-module), or your organization's secret store of choice. Do not print it to CI logs or commit it anywhere.

## Security Features

This module is **secure by default**:

- **Password handling**: the master password is never a plain literal. Leave `password` unset (`null`, the default) and the module generates one via `random_password.master` (32 characters, RDS-safe special-character set); the value is marked `sensitive` end to end and only surfaced through the `generated_password` output - never logged, never written into a resource argument as a literal. Supplying your own `password` is also supported and takes precedence, for callers who already have a secrets workflow.
- **Encryption at rest**: `storage_encrypted` defaults to `true`.
- **Deletion protection**: `deletion_protection` defaults to `true` - a stray `apply`/`destroy` cannot silently drop the database. `skip_final_snapshot` defaults to `false`; only flip it to `true` for throwaway/example environments, never for anything that matters.
- **Backups**: `backup_retention_period` defaults to 7 days of automated backups.
- **No implicit network exposure**: this module does not create a VPC or security groups - you must explicitly pass existing `subnet_ids` and `vpc_security_group_ids`, keeping network exposure a reviewed decision made outside this module.

## Version

Current version: **v1.0.0**

## License

MIT

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~> 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.9.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_db_instance.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance) | resource |
| [aws_db_subnet_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group) | resource |
| [random_password.master](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allocated_storage_gb"></a> [allocated\_storage\_gb](#input\_allocated\_storage\_gb) | Allocated storage in GiB. | `number` | `20` | no |
| <a name="input_backup_retention_period"></a> [backup\_retention\_period](#input\_backup\_retention\_period) | Number of days to retain automated backups. | `number` | `7` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Enable deletion protection on the instance. Defaults to true, consistent with the other database-like modules in this catalog; set to false deliberately for throwaway environments. | `bool` | `true` | no |
| <a name="input_engine"></a> [engine](#input\_engine) | Database engine for the instance. One of: postgres, mysql, mariadb. | `string` | n/a | yes |
| <a name="input_engine_version"></a> [engine\_version](#input\_engine\_version) | Engine version, e.g. "16.4" for postgres or "8.0" for mysql. | `string` | n/a | yes |
| <a name="input_identifier"></a> [identifier](#input\_identifier) | Identifier of the RDS instance (aws\_db\_instance.identifier). | `string` | n/a | yes |
| <a name="input_instance_class"></a> [instance\_class](#input\_instance\_class) | RDS instance class. | `string` | `"db.t3.micro"` | no |
| <a name="input_multi_az"></a> [multi\_az](#input\_multi\_az) | Enable Multi-AZ deployment for high availability. | `bool` | `false` | no |
| <a name="input_password"></a> [password](#input\_password) | Master password for the database. When null (the default), a random password is generated via the random\_password resource and surfaced through the generated\_password output - never hardcode a password here or in any example. Retrieve the generated value with `terraform output` and store it in a secrets manager (e.g. this catalog's aws-secrets-manager-module); do not leave it unmanaged. | `string` | `null` | no |
| <a name="input_skip_final_snapshot"></a> [skip\_final\_snapshot](#input\_skip\_final\_snapshot) | Skip taking a final snapshot when the instance is deleted. true is convenient for throwaway/example environments (faster, no leftover snapshot) but risky for production, where a final snapshot is usually the last recovery point - keep this false for anything that matters. | `bool` | `false` | no |
| <a name="input_storage_encrypted"></a> [storage\_encrypted](#input\_storage\_encrypted) | Whether to encrypt the underlying storage at rest. | `bool` | `true` | no |
| <a name="input_storage_type"></a> [storage\_type](#input\_storage\_type) | Storage type for the instance (e.g. gp3, gp2, io1). | `string` | `"gp3"` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Subnet IDs used to build the DB subnet group this module creates (aws\_db\_subnet\_group). This module does not create the VPC or subnets themselves. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the instance and subnet group. | `map(string)` | `{}` | no |
| <a name="input_username"></a> [username](#input\_username) | Master username for the database. | `string` | n/a | yes |
| <a name="input_vpc_security_group_ids"></a> [vpc\_security\_group\_ids](#input\_vpc\_security\_group\_ids) | Existing security group IDs attached to the instance. This module does not create security groups - supply IDs from a security-group module or inline resources. | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_generated_password"></a> [generated\_password](#output\_generated\_password) | Master password generated by this module via random\_password, when the caller did not supply var.password. Empty string when a password was supplied by the caller. Retrieve with `terraform output -raw generated_password` and store it in a secrets manager immediately - it is not persisted anywhere else by this module. |
| <a name="output_instance_arn"></a> [instance\_arn](#output\_instance\_arn) | ARN of the RDS instance. |
| <a name="output_instance_endpoint"></a> [instance\_endpoint](#output\_instance\_endpoint) | Connection endpoint of the RDS instance (host:port). |
| <a name="output_instance_id"></a> [instance\_id](#output\_instance\_id) | ID of the RDS instance. |
<!-- END_TF_DOCS -->

---

## Part of the AIRCLOUD AWS module catalog

Browse all modules with usage snippets in the [module catalog](https://aircloud-pl.github.io/) or on [github.com/AIRCLOUD-PL](https://github.com/AIRCLOUD-PL). Built and maintained by [AIRCLOUD](https://aircloud.com.pl): DevOps, cloud and AI engineering. Need a hand with AWS landing zones or platform engineering? See [aircloud.com.pl/consulting](https://aircloud.com.pl/consulting).
