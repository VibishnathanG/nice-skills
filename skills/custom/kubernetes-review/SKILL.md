# Kubernetes Review Custom Skill
# Developed by Custom

Reviews Kubernetes manifest definitions for deployment health, scaling and security.

## Guidelines
- Check that CPU/memory limits and requests are defined for all containers.
- Verify that standard readiness and liveness probes are configured.
- Disallow containers running as root (`runAsNonRoot: true`).
