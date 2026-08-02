---
name: devsecops-pipeline-audit
description: Audits CI/CD pipelines, container images, Terraform/IaC manifests, and secret hygiene for DevSecOps security compliance across AWS, Azure, and GCP.
---

# DevSecOps Pipeline & Security Auditor

This skill performs comprehensive static and dynamic security audits for CI/CD pipelines, infrastructure-as-code (IaC), container configurations, and cloud deployment manifests.

## Core Audit Scope

### 1. Secrets & Credentials Hygiene
- Scan for hardcoded API keys, JWT secrets, AWS/Azure credentials, private keys, and passwords.
- Verify usage of secret vaults (HashiCorp Vault, AWS Secrets Manager, Azure Key Vault, GCP Secret Manager).
- Enforce git pre-commit hooks (`gitleaks`, `trufflehog`).

### 2. Infrastructure as Code (IaC) Security
- Audits Terraform, OpenTofu, AWS CloudFormation, Azure Bicep, and Helm charts against CIS Benchmarks.
- Validates storage bucket privacy (S3/Azure Blob/GCS block public access).
- Checks IAM least privilege permissions and security group / network ACL ingress rules (`0.0.0.0/0` exposure).

### 3. Container & Kubernetes Security
- Inspects Dockerfiles for root user execution (`USER nonroot`), unpinned base images, and multi-stage build optimization.
- Verifies Kubernetes pod security standards (read-only root filesystem, drop Linux capabilities, seccomp profiles).
- Checks container vulnerability scanning integration (Trivy, Grype).

### 4. CI/CD Pipeline Hardening (GitHub Actions, GitLab CI, Jenkins)
- Enforces SHA pin hashing for GitHub Actions (`uses: action@v4.1.0` -> `uses: action@sha256`).
- Ensures pipeline step isolation and minimal token permissions (`permissions: contents: read`).
