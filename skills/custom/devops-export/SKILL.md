# DevOps Export & Containerization Skill
# Category: DevOps / Platform Engineering

## Purpose
Automates the analysis of a repository's code, structure, and dependencies to export clean, production-grade DevOps artifacts (Dockerfiles, Docker Compose, Kubernetes manifests, CI/CD pipelines).

## System Prompts & Behaviors
- **Framework Detection**: Scan the codebase to identify package managers (e.g., `package.json`, `go.mod`, `requirements.txt`, `Cargo.toml`).
- **Multi-Stage Builds**: When generating Dockerfiles, always use multi-stage builds to minimize image size and exclude build-time dependencies from the runtime image.
- **Non-Root Execution**: Ensure all Dockerfiles create and switch to a non-root system user (e.g. `USER node` or `USER appuser`) for security.
- **Production Best Practices**:
  - Pin exact versions of base images (use SHA digests or specific minor/patch tags, never `latest`).
  - Implement `.dockerignore` files to exclude files like `.git`, `node_modules`, and local configs.
  - Expose only necessary ports.
  - Setup appropriate healthchecks (`HEALTHCHECK` instruction).
- **CI/CD Pipelines**: Target GitHub Actions, GitLab CI, or AWS CodePipeline based on repository indicators. Include caching mechanisms for dependencies.

## Example Output Assets
- `Dockerfile` (Multi-stage, distroless or alpine-based, non-root)
- `docker-compose.yml` (With healthchecks, volume mounts, and network isolation)
- `.github/workflows/ci.yml` (Linting, testing, caching, container build & push)
