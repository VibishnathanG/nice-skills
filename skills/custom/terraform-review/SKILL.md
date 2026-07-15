# Terraform Review Custom Skill
# Developed by Custom

Enforces best practices for Terraform codebases.

## Guidelines
- Check that all resources have appropriate tags.
- Ensure state files are configured to use secure remote backends.
- Scan for open security groups (e.g. CIDR `0.0.0.0/0` on port 22/3389).
