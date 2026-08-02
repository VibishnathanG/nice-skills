---
name: aiops-log-anomaly-analyzer
description: Parses telemetry, trace logs, and metrics for automated incident root-cause analysis, anomaly detection, and predictive remediation in production environments.
---

# AIOps Log & Anomaly Analyzer

This skill provides automated telemetry parsing, log pattern extraction, metrics correlation, and root-cause diagnostic capabilities for production system incidents.

## Capabilities

### 1. Log Parsing & Pattern Mining
- Parses structured (JSON, Logfmt) and unstructured (Syslog, K8s pod logs) log streams.
- Groups log spikes using regex pattern clusters, stack trace hashes, and anomaly frequency scoring.
- Highlights cascading failures, database connection pool exhaustions, and HTTP 5xx surge roots.

### 2. Metrics & Telemetry Correlation
- Correlates OpenTelemetry traces with Prometheus metrics (`container_cpu_usage_seconds_total`, `http_request_duration_seconds`).
- Analyzes memory leak signatures (heap consumption growth vs garbage collection cycles).
- Diagnoses network bottleneck metrics (`tcp_retrans`, DNS resolution latency spikes).

### 3. Incident Triage & Automated RCA Summaries
- Generates post-mortem root-cause analysis (RCA) reports with blast radius estimation.
- Recommends actionable incident remediation steps (e.g. scale deployment, restart pod, rollback commit, flush cache).
