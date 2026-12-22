---
name: npm-audit
description: Use npm audit to scan Node.js package dependencies for known vulnerabilities, review audit reports, apply safe fixes, and configure CI behavior for npm-managed projects.
---

# npm audit

## Purpose

Audit npm dependency trees for known vulnerabilities and guide safe remediation.

## Use When

- Reviewing `package.json` or lockfile dependency changes.
- Checking Node.js projects for known package vulnerabilities.
- Triage npm audit findings, advisories, and fix recommendations.
- Adding npm audit checks to CI.

## Inputs

- `package.json`, `package-lock.json`, npm version, Node version, and registry configuration
- npm audit output, advisories, severity levels, paths, and fix suggestions

## Process

1. Confirm the project uses npm and has a valid lockfile.
2. Run npm audit with an explicit production/dev scope appropriate to the review.
3. Triage vulnerabilities by severity, affected path, exploitability, and dependency scope.
4. Prefer non-breaking upgrades; treat force fixes as potentially breaking.
5. Document unresolved advisories with reason, owner, and follow-up.

## Outputs

- npm audit command and results
- Vulnerability triage
- Safe fix recommendations
- CI setup notes

## Documentation

- [npm audit documentation](https://docs.npmjs.com/cli/v10/commands/npm-audit/)
- [Security tooling setup](../../docs/security-tooling-setup.md)
