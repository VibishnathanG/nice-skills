---
name: mlops-model-governance
description: Guides MLOps model artifact versioning, MLflow/Kubeflow tracking, model drift monitoring, data lineage, and production deployment packaging.
---

# MLOps Model Governance & Lifecycle Manager

This skill structures MLOps workflows for model lifecycle tracking, experiment versioning, data drift monitoring, and production inference deployment.

## Key Capabilities

### 1. Model Tracking & Registry
- Configures experiment logging with MLflow, Weights & Biases, or Neptune.
- Validates model artifact signature metadata (input/output tensors, dependency lockfiles, model hashes).
- Enforces semantic versioning (`v1.2.0-staging`, `v1.2.0-prod`) and model registry promotion gates.

### 2. Data & Model Drift Detection
- Monitors feature distribution shifts using Population Stability Index (PSI) and Kolmogorov-Smirnov tests.
- Configures automated retraining triggers based on accuracy metric thresholds and data drift warnings.

### 3. Production Inference Packaging
- Designs containerized inference endpoints (Triton Inference Server, FastAPI, Ray Serve, TorchServe).
- Implements shadow deployments, canary rollouts, and A/B testing routing logic for model candidates.
