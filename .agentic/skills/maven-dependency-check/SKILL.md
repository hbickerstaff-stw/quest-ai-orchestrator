---
name: maven-dependency-check
description: Use the OWASP Dependency-Check Maven plugin to scan Maven dependency trees for CVEs, configure build thresholds, manage NVD data, produce reports, and triage findings.
---

# Maven Dependency-Check

## Purpose

Run OWASP Dependency-Check from Maven builds and CI pipelines.

## Use When

- Reviewing Maven `pom.xml` dependency or plugin changes.
- Adding CVE checks to Java Maven projects.
- Producing Maven dependency vulnerability reports.
- Configuring build failure thresholds, suppressions, or NVD cache behavior.

## Inputs

- Maven version, Java version, `pom.xml`, parent POMs, modules, and dependency tree
- Dependency-Check Maven plugin version and configuration
- NVD API key or mirror setup, suppression files, and generated reports

## Process

1. Confirm Maven project structure and plugin management conventions.
2. Configure the Dependency-Check Maven plugin using project conventions.
3. Set explicit report format and failure threshold.
4. Run the scan, expecting first-run NVD data setup to take longer.
5. Triage CVEs by dependency path, runtime scope, fixed version, and exploitability.
6. Use suppressions only for documented false positives or accepted risk.

## Outputs

- Maven plugin configuration or command
- Dependency vulnerability report
- Remediation or suppression plan
- CI setup notes

## Documentation

- [Dependency-Check Maven usage](https://jeremylong.github.io/DependencyCheck/dependency-check-maven/)
- [OWASP Dependency-Check](https://owasp.org/www-project-dependency-check/)
- [Security tooling setup](../../docs/security-tooling-setup.md)
