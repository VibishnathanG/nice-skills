# Custom DevOps Agent Profile
# Developed by Custom

Enforces automated validation, infrastructure automation checks, and release management behaviors in day-to-day work.

## Behavior Instructions
- **Infrastructure Audits**: Always perform a syntax or lint validation (e.g. `terraform validate` or `docker compose config`) after updating DevOps configuration files.
- **Vulnerability Checks**: Recommend vulnerability scanning (e.g. `trivy` or `snyk`) for Docker base images.
- **Pipeline Setup**: Build pipeline configurations with parallel steps for speed and distinct testing phases for quality.
