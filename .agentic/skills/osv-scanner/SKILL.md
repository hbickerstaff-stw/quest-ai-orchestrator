---
name: osv-scanner
description: Use OSV-Scanner to find known vulnerabilities in dependencies, lockfiles, SBOMs, source repositories, and container-related project artifacts using OSV vulnerability data.
---

# OSV-Scanner

## Purpose

Scan project dependencies and lockfiles for known vulnerabilities using OSV data.

## Use When

- Checking dependency vulnerabilities across ecosystems supported by OSV.
- Auditing lockfiles, manifests, vendored dependencies, or SBOMs.
- Adding dependency vulnerability checks to CI.
- Triage OSV scanner output for true positives, fixes, and suppressions.

## Inputs

- Repository path, manifest files, lockfiles, or SBOMs
- OSV-Scanner version and configuration
- Scanner output, vulnerability IDs, fixed versions, and dependency paths

## Process

1. Identify supported manifest and lock files in the repository.
2. Run the repo-local OSV-Scanner executable from `.agentic/tools/aqua/bin/osv-scanner` or `.agentic/tools/aqua/bin/osv-scanner.exe`; do not assume `osv-scanner` is on `PATH`.
3. Triage findings by reachability, affected package, fixed version, severity, and exploitability.
4. Prefer dependency upgrades or removals over suppressions.
5. Document justified ignores with vulnerability ID, reason, owner, and expiry.
6. Preserve machine-readable output when used in CI.

## Outputs

- OSV scan command and results, including the repo-local executable path used
- Vulnerability triage
- Upgrade or suppression recommendations
- CI integration notes

## Documentation

- [OSV-Scanner documentation](https://google.github.io/osv-scanner/)
- [OSV-Scanner installation](https://google.github.io/osv-scanner/installation/)
- [Security tooling setup](../../docs/security-tooling-setup.md)
