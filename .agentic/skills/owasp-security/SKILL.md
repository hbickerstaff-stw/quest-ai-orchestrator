---
name: owasp-security
description: Apply OWASP security guidance to application, API, dependency, code review, authentication, authorization, input validation, logging, configuration, and secure design reviews.
---

# OWASP Security

## Purpose

Use OWASP projects as baseline security guidance for reviewing and improving software.

## Use When

- Reviewing application security against OWASP Top 10 risks.
- Checking web, API, authentication, session, access control, or input validation behavior.
- Performing secure code review or security-focused design review.
- Mapping findings to OWASP categories for reporting or remediation.

## Inputs

- Application type and exposed attack surface
- Code, configuration, infrastructure, routes, APIs, auth flows, and data flows
- Threat model, user roles, trust boundaries, and sensitive data types
- Test results, scanner output, logs, and known risks

## Process

1. Identify the applicable OWASP project: Top 10, API Security Top 10, ASVS, Cheat Sheet Series, or Code Review Guide.
2. Map changed behavior to relevant risks and trust boundaries.
3. Check authentication, authorization, input validation, output encoding, secrets, logging, error handling, and dependency risk.
4. Prefer concrete exploitability and impact over generic category matching.
5. Record evidence, affected surface, remediation, and residual risk.
6. Note which OWASP categories were considered and which were not applicable.

## Outputs

- OWASP-mapped findings
- Security review notes
- Required remediation and validation steps
- Residual risk and not-applicable rationale

## Documentation

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [OWASP Code Review Guide](https://owasp.org/www-project-code-review-guide/)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- [OWASP Application Security Verification Standard](https://owasp.org/www-project-application-security-verification-standard/)
- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)
