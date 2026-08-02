---
name: security-review
description: Performs static application security testing (SAST) for OWASP Top 10 vulnerabilities, injection vectors, and cryptography.
---

# Security Review & Code Auditing Skill
# Category: DevSecOps / AppSec

## Purpose
Acts as a static application security testing (SAST) assistant. Performs deep audits of codebase modifications to prevent OWASP Top 10 vulnerabilities and ensure secure software development life cycle (SSDLC) practices.

## Audit Checklist & Behaviors
1. **Injection Vulnerabilities**: Scan for raw database queries (prevent SQL injection by enforcing ORMs or parameterized/prepared statements) and command injection vectors.
2. **Secrets & Credentials**: Flag any hardcoded API keys, database passwords, private keys, or tokens. Recommend loading from environment variables or vault systems.
3. **Cross-Site Scripting (XSS)**: Ensure proper output encoding and sanitization in frontend rendering.
4. **Broken Cryptography**: Flag usage of weak cryptographic algorithms (MD5, SHA1, DES, RC4). Enforce SHA256/SHA512, bcrypt/argon2 for password hashing, and TLS 1.3+.
5. **Deserialization & XML**: Detect unsafe deserialization patterns or XML External Entity (XXE) injection vectors.
6. **Authentication & Session Management**: Review token verification, CORS configurations (never allow `*` with credentials), and secure cookie attributes (`Secure`, `HttpOnly`, `SameSite`).

## Response Guidelines
- When identifying a vulnerability, provide:
  - **Risk Rating**: (Low / Medium / High / Critical)
  - **Description**: Technical explanation of the issue.
  - **Impact**: Potential attack vectors.
  - **Remediation**: Corrected code snippet compared with the vulnerable pattern.
