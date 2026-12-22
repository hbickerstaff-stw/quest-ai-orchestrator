---
name: semgrep-scanner
description: Use Semgrep for static analysis, security rules, custom rules, CI scanning, and triage of code-level vulnerabilities across supported languages.
---

# Semgrep Scanner

## Purpose

Use Semgrep to find code-level security and correctness issues through static analysis rules.

## Use When

- Reviewing code for injection, unsafe deserialization, path traversal, SSRF, auth bypass, secrets misuse, or insecure APIs.
- Running language-aware security checks in CI.
- Writing or tuning Semgrep rules for project-specific patterns.
- Triage Semgrep findings and false positives.

## Inputs

- Repository path and target languages
- Semgrep version, ruleset, config, and CI mode
- Findings with rule IDs, paths, lines, and dataflow evidence

## Process

1. Choose a ruleset appropriate to the language and risk surface.
2. Run the repo-local Semgrep executable from `.agentic/venv/bin/semgrep` or `.agentic/venv/Scripts/semgrep.exe`; do not assume `semgrep` is on `PATH`.
3. Triage findings by reachability, exploitability, data sensitivity, and trust boundary.
4. Prefer code fixes over ignores.
5. Add custom rules only for repeatable project-specific risk.
6. Document ignores with rule ID, reason, owner, and expiry.

## Outputs

- Semgrep command and findings, including the repo-local executable path used
- Triage and remediation notes
- Custom rule guidance when needed
- CI setup notes

## Documentation

- [Semgrep documentation](https://docs.semgrep.dev/)
- [Semgrep quickstart](https://docs.semgrep.dev/getting-started/quickstart)
- [Security tooling setup](../../docs/security-tooling-setup.md)
