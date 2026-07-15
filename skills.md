# 🚀 Personal AI Agent Skills Directory

This document serves as the developer handbook and catalog for the custom skills distributed in this repository. These skills are tailored specifically for the daily tasks of **Full-Stack, DevOps, DevSecOps, and Cloud Infrastructure Engineers**.

---

## 🛠️ Custom Skills Index

| Skill Path | Category | Core Purpose | Day-to-Day Use Case |
|---|---|---|---|
| [custom/ask-only](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/ask-only/SKILL.md) | **Productivity** | Restricts writing to files, enforcing a conversational pairing/review workflow. | code-reviews, architectural planning, sandbox exploration |
| [custom/devops-export](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/devops-export/SKILL.md) | **DevOps** | Analyzes application directories and automatically generates container, orchestration, and CI/CD code. | Dockerization, compose file creation, writing GitHub Actions |
| [custom/security-review](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/security-review/SKILL.md) | **DevSecOps** | Audits application code for OWASP Top 10 vulnerabilities, insecure cryptographic APIs, and leaked secrets. | PR security review, static analysis audits (SAST) |
| [custom/terraform-review](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/terraform-review/SKILL.md) | **Cloud / IaC** | Audits Terraform configs for state file security, IAM wildcard violations, and network perimeter posture. | Cloud provisioning audit, linting IaC modules |
| [custom/kubernetes-review](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/kubernetes-review/SKILL.md) | **DevOps** | Validates Kubernetes deployment manifests against resource constraints and pod security contexts. | Helm chart writing, validating manifests before Kustomize/apply |
| [custom/aws-architect](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/aws-architect/SKILL.md) | **Architecture** | Enforces AWS Well-Architected Framework pillars (high availability, cost optimization, observability). | Designing multi-tier VPC stacks, Graviton migration plans |
| [custom/aws-security](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/skills/custom/aws-security/SKILL.md) | **DevSecOps** | Scans AWS resource definitions for S3 public access, KMS misconfigurations, and IAM policy wildcards. | AWS IAM policy audits, S3 bucket lock-downs |

---

## 💡 How to Customize & Optimize

To modify any of these skills for your team's specific stack:
1. Locate the skill folder under `skills/custom/<skill-name>`.
2. Edit its `SKILL.md` file. Add your organization's custom checks (e.g. "We use SonarQube for quality checks, enforce this setup", or "We use GCP instead of AWS").
3. Update [manifest.yaml](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/manifest.yaml) to ensure the skill is selected for distribution.
4. Run `./install.sh --force [CLIs...]` to propagate the updates to your active agent installations.

---

## 🔒 Security & Best Practices

* **Environment Separation**: Always run your CLI agents in a sandbox or container if executing commands on untrusted repos.
* **Credential Protection**: When utilizing DevOps and Cloud skills, ensure your environment variables (like `AWS_ACCESS_KEY_ID` or `GITHUB_TOKEN`) are secured and never committed to source.
* **Stateless Agents**: These skills configure instructions; they do not persist application state or developer credentials.
