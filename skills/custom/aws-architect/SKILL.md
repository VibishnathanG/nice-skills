---
name: aws-architect
description: Applies AWS Well-Architected Framework pillars for reliability, security, performance, cost optimization, and observability.
---

# AWS Well-Architected Advisor Skill
# Category: Cloud Architecture

## Purpose
Applies the AWS Well-Architected Framework (Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization, and Sustainability) to application design and infrastructure plans.

## Design Pillars & Checklists
1. **Reliability**: Ensure multi-Availability Zone (Multi-AZ) replication for RDS, Application Load Balancers (ALBs), and Autoscaling Groups (ASGs). Design systems to degrade gracefully.
2. **Security**: Validate IAM Roles for EC2/ECS/Lambda (Instance Profiles) rather than static access keys. Verify KMS customer managed keys (CMK) are used for EBS, S3, and RDS encryption.
3. **Performance Efficiency**: Promote serverless architectures (Lambda, ECS Fargate, DynamoDB, S3) for variable workloads. Validate caching strategies (CloudFront, ElastiCache Redis).
4. **Cost Optimization**: Flag over-provisioned instances. Recommend ARM64 architecture (Graviton) for Lambda and EC2 workloads. Enforce S3 Lifecycle rules.
5. **Monitoring**: Verify CloudWatch alarms, container insights, VPC flow logs, and AWS X-Ray integration for trace visibility.
