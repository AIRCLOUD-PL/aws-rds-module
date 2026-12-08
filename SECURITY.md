# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Terraform module, please report it to our security team.

### How to Report

1. **Do not create a public GitHub issue** for security vulnerabilities
2. Email security@aircloud.pl with details
3. Include:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if any)

### Response Timeline

- **Initial Response**: Within 24 hours
- **Vulnerability Assessment**: Within 72 hours
- **Fix Development**: Within 1-2 weeks for critical issues
- **Public Disclosure**: After fix is deployed

## Security Best Practices

This module implements several security best practices:

- **No hardcoded credentials**: the master password is never a plain literal anywhere in this module or its examples. When the caller does not supply `password`, the module generates one with `random_password` and marks it `sensitive`.
- **Encryption at rest**: `storage_encrypted` defaults to `true`.
- **Deletion protection**: `deletion_protection` defaults to `true`, so a stray `terraform destroy` or `apply` cannot silently drop a production database.
- **Least privilege networking**: this module does not create VPCs or security groups — callers must supply existing `subnet_ids` and `vpc_security_group_ids`, keeping network exposure an explicit, reviewed decision outside this module.
- **Compliance**: Supports various compliance frameworks (CIS, NIST, etc.)

## Security Scanning

We use automated tools to scan for vulnerabilities:

- **Checkov**: Infrastructure as Code security scanning
- **TFLint**: Terraform linting and best practices
- **Trivy**: Container and IaC vulnerability scanning
- **gitleaks**: secret scanning run before every commit to this repository

## Contact

For security-related questions: security@aircloud.pl
