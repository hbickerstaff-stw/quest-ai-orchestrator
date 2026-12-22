---
name: pip-audit
description: Use pip-audit to scan Python environments, projects, requirements files, and lock files for known vulnerabilities and produce human-readable, JSON, or CycloneDX output.
---

# pip-audit

## Purpose

Audit Python dependencies for known vulnerabilities using Python packaging advisory data and OSV-compatible sources.

## Use When

- Reviewing Python dependency changes.
- Auditing `requirements.txt`, local environments, or Python projects.
- Producing SBOM or machine-readable vulnerability output.
- Adding Python dependency vulnerability checks to CI.

## Inputs

- Python version, environment, project path, requirements files, lock files, and package metadata
- pip-audit version and output format
- Vulnerability findings, aliases, fixed versions, and dependency paths

## Process

1. Identify the dependency source: environment, requirements file, project path, or lock file.
2. Run the repo-local pip-audit executable from `.agentic/venv/bin/pip-audit` or `.agentic/venv/Scripts/pip-audit.exe`; do not assume `pip-audit` is on `PATH`.
3. Triage findings by package, fixed version, reachability, and runtime exposure.
4. Prefer pinned upgrades and lockfile refreshes over ignores.
5. Document ignored vulnerabilities with ID, reason, owner, and expiry.

## Outputs

- pip-audit command and results, including the repo-local executable path used
- Python vulnerability triage
- Upgrade or ignore recommendations
- CI setup notes

## Documentation

- [pip-audit on PyPI](https://pypi.org/project/pip-audit/)
- [Security tooling setup](../../docs/security-tooling-setup.md)
