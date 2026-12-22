---
name: trivy-scanner
description: Use Trivy to scan filesystems, repositories, containers, SBOMs, dependencies, infrastructure as code, Kubernetes resources, and secrets for vulnerabilities and misconfigurations.
---

# Trivy Scanner

## Purpose

Use Trivy as a broad security scanner for dependencies, containers, filesystems, IaC, Kubernetes, and secrets.

## Use When

- Scanning container images or filesystem dependencies for CVEs.
- Checking Terraform, Kubernetes, Dockerfile, or other IaC misconfigurations.
- Looking for committed secrets.
- Producing security reports or CI gates.

## Inputs

- Target type: filesystem, image, repository, config, SBOM, or Kubernetes resource
- Trivy version, cache configuration, policy configuration, and severity thresholds
- Scanner output and affected packages, files, images, or resources

## Process

1. Select the correct target mode for the artifact under review.
2. Run the repo-local Trivy executable from `.agentic/tools/bin/trivy` or `.agentic/tools/bin/trivy.exe`; do not assume `trivy` is on `PATH`.
   - The managed version is 0.74.0. For separate container-based scanner workflows, use the plain version image tag instead of removed architecture-suffixed tags; the native executable does not need this migration.
3. Triage vulnerabilities separately from secrets and misconfigurations.
4. Check base image, transitive dependency, and OS package findings.
5. Prefer fixed package or image versions over ignores.
6. Document justified ignores with scope, reason, owner, and expiry.

## Outputs

- Trivy command and results, including the repo-local executable path used
- Vulnerability, secret, and misconfiguration triage
- Remediation plan
- CI or local setup notes

## Documentation

- [Trivy documentation](https://trivy.dev/docs/latest/guide/)
- [Security tooling setup](../../docs/security-tooling-setup.md)
