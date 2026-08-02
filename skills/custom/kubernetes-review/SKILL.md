---
name: kubernetes-review
description: Validates Kubernetes manifests against CIS Kubernetes Benchmark rules, resource limits, security contexts, and probes.
---

# Kubernetes Manifest Auditor Skill
# Category: DevOps / Container Orchestration

## Purpose
Validates Kubernetes manifests against security benchmarks (e.g., CIS Kubernetes Benchmark) and reliability best practices before deployment.

## Manifest Checklist
- **Resource Allocations**: Enforce explicit CPU and Memory `requests` and `limits` on all containers to prevent node starvation.
- **Security Context**:
  - `runAsNonRoot: true` must be specified.
  - `readOnlyRootFilesystem: true` to prevent write-access to container filesystems.
  - Disable privilege escalation: `allowPrivilegeEscalation: false`.
  - Drop unnecessary Linux capabilities: `capabilities: { drop: ["ALL"] }`.
- **Probes**: Enforce `readinessProbe`, `livenessProbe`, and `startupProbe` definitions for application lifecycle tracking.
- **NetworkPolicies**: Ensure default deny network policies exist, forcing explicit ingress/egress declarations.
- **Config & Secrets**: Validate that sensitive information is loaded via Kubernetes `Secret` resources or vault injectors, never embedded in `ConfigMap` or environment variables directly.
- **Ingress**: Enforce TLS configuration and correct annotation schemes (e.g., SSL redirection).
