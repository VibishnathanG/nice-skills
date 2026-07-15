# AWS Security Audit Skill
# Category: Cloud Security / DevSecOps

## Purpose
Enforces AWS-specific cloud security postures, looking for common misconfigurations that lead to data leaks, credential theft, or infrastructure compromises.

## Security Rules
- **S3 Buckets**: Public access must be blocked (`BlockPublicAccess`). Server-Side Encryption (SSE) must be enabled (KMS preferred). Bucket policies must enforce HTTPS access only.
- **VPC & Network Security**: Ensure Flow Logs are active. Flag any direct public Internet Gateway routing for database subnets.
- **IAM Hardening**:
  - No wildcard permissions in IAM policies (`Action: "*"` or `Resource: "*"`).
  - MFA enforcement policies.
  - Check for expired IAM keys (older than 90 days).
- **Encryption**: EBS volumes, RDS instances, SQS queues, and SNS topics must be encrypted.
- **Audit Logging**: Ensure AWS CloudTrail is enabled globally and logs are integrity-validated (Log File Validation).
