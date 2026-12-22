---
name: owasp-dependency-check
description: Use OWASP Dependency-Check to identify publicly disclosed vulnerabilities in project dependencies using NVD data, including CLI, build plugin, cache, suppression, and report workflows.
---

# OWASP Dependency-Check

## Purpose

Scan dependencies for known vulnerabilities using OWASP Dependency-Check and NVD-backed data.

## Use When

- Auditing Java, Maven, Gradle, .NET, JavaScript, Python, Ruby, PHP, or mixed dependency trees supported by Dependency-Check.
- Producing dependency vulnerability reports.
- Adding NVD-backed dependency checks to CI.
- Managing suppressions or false positives.

## Inputs

- Dependency manifests, lockfiles, build files, or repository path
- Repo-local Dependency-Check path, NVD API key or mirror configuration, cache path, and suppression files
- Generated reports and CVE findings

## Process

1. Identify the ecosystem and preferred integration: CLI, Maven plugin, Gradle plugin, Ant task, or other supported mode.
   - The managed CLI is version 13.0.0 and requires Java 11+. Review removed deprecated options and Nexus V2 integrations before migrating custom configuration; use the migration notes in the security tooling setup document. Build plugin versions are managed by the target project, not this installer.
2. Configure NVD access, cache behavior, output format, and failure threshold.
3. Run repo-local Dependency-Check from `.agentic/tools/dependency-check/dependency-check/bin/dependency-check.sh` or `.agentic/tools/dependency-check/dependency-check/bin/dependency-check.bat`; do not assume it is on `PATH`.
4. Triage CVEs by affected component, version, fixed version, scope, and exploitability.
5. Use suppressions only for documented false positives or non-exploitable cases.
6. Keep suppression files reviewed and time-bounded.

## Outputs

- Dependency-Check command or plugin configuration
- Vulnerability report summary
- Remediation or suppression plan
- CI setup notes

## Documentation

- [OWASP Dependency-Check](https://owasp.org/www-project-dependency-check/)
- [Dependency-Check GitHub repository](https://github.com/dependency-check/DependencyCheck)
- [Security tooling setup](../../docs/security-tooling-setup.md)
