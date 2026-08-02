# System Design & Site Reliability (SRE) Instructions

## Reliability & Resiliency Directives
- **Fault Tolerance**: Design all distributed services with circuit breakers, graceful degradation fallbacks, and rate-limiting middleware.
- **Idempotency**: All REST API endpoints (`PUT`, `POST`) handling financial or state-altering transactions must mandate unique `Idempotency-Key` headers.
- **Observability Tracing**: Propagate W3C Trace Context headers (`traceparent`, `tracestate`) across HTTP/gRPC microservice boundaries.
- **Health Verification**: Expose separate `/health/liveness` and `/health/readiness` probes for orchestration systems (Kubernetes/ECS).
