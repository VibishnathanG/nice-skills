# DevSecOps & Security Compliance Instructions

## General Directives
- **Zero Hardcoded Credentials**: Never commit plaintext API keys, tokens, or passwords to git. Always use environment variable references or vault mechanisms.
- **Least Privilege Principle**: All IAM roles, Kubernetes service accounts, and database users must restrict permissions strictly to required resources.
- **Container Hardening**: Dockerfiles must run as non-root users (`USER 10001`), use pinned base image digest SHAs, and exclude unnecessary tooling.
- **Pipeline Integrity**: CI/CD pipeline actions must be pinned by SHA commitment rather than mutable version tags.
