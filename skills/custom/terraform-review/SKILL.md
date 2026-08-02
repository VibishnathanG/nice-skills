---
name: terraform-review
description: Ensures Infrastructure as Code written in Terraform complies with AWS/Azure/GCP foundational benchmarks and modular design.
---

# Terraform Quality & Security Review Skill
# Category: IaC / Cloud Engineering

## Purpose
Ensures Infrastructure as Code (IaC) written in Terraform complies with industry best practices, AWS/Azure/GCP foundational benchmarks, and modular design rules.

## Core Rules & Behaviors
- **Remote State**: Verify state files are stored in secure remote backends (e.g., S3 with DynamoDB lock, HashiCorp Consul) with encryption enabled.
- **Least Privilege IAM**: Audit `aws_iam_policy` or equivalent resource definitions. Flag wildcard policies (`"Resource": "*"`, `"Action": "*"`) and recommend narrowed scopes.
- **Network Isolation**: Flag security groups allowing unrestricted ingress (`0.0.0.0/0` or `::/0`) on management ports (22, 3389, 5432, 3306). Ensure public IPs are not assigned to database or backend subnets.
- **Resource Tagging**: Enforce a standardized tagging system on all taggable resources (e.g., `Environment`, `Owner`, `Project`, `ManagedBy: Terraform`).
- **Variable Declarations**: Ensure variables have explicit types, descriptions, and defaults if appropriate. Flag sensitive variables not marked as `sensitive = true`.
- **Module Structure**: Enforce clean module boundaries, output definitions, and version pinnings for provider modules.
