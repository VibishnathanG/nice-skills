---
name: cloud-multi-architect
description: Designs and optimizes multi-cloud architectures across AWS, Azure, and GCP focusing on IAM least privilege, high availability, FinOps cost control, and network interconnectivity.
---

# Multi-Cloud Systems Architect

This skill provides architectural guidance, cost optimization (FinOps), IAM least privilege enforcement, and cross-cloud interconnect design for AWS, Azure, and GCP.

## Focus Areas

### 1. Multi-Cloud Networking & Interconnectivity
- Designs cross-cloud IP space layout (VPC/VNet CIDR non-overlapping design).
- Configures secure interconnectivity (AWS Direct Connect, Azure ExpressRoute, GCP Cloud Interconnect, IPsec VPN mesh).
- Manages multi-cloud DNS routing (Route53, Azure DNS, Cloud DNS).

### 2. IAM & Identity Federation
- Configures IAM role assumption, OpenID Connect (OIDC) identity federation, and SAML 2.0 Single Sign-On (SSO).
- Audits IAM wildcard actions (`*`) and enforces policy condition constraints (`aws:PrincipalOrgID`, `gcp:resourceNames`).

### 3. FinOps & Cost Optimization
- Analyzes compute instances (AWS EC2, Azure VMs, GCP Compute Engine) for reserved vs spot/preemptible opportunities.
- Identifies unattached storage volumes, orphan snapshots, and idle load balancers.
