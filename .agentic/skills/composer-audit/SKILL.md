---
name: composer-audit
description: Use Composer audit to scan PHP Composer dependencies for known security advisories, triage findings, and configure CI checks for Composer-managed projects.
---

# Composer Audit

## Purpose

Audit PHP Composer dependencies for known security advisories.

## Use When

- Reviewing `composer.json` or `composer.lock` dependency changes.
- Checking PHP projects for vulnerable packages.
- Adding Composer vulnerability checks to CI.
- Triage Composer security advisories and remediation paths.

## Inputs

- Composer version, `composer.json`, `composer.lock`, repository configuration, and PHP platform constraints
- Composer audit output, package names, advisory IDs, affected versions, and fixed versions

## Process

1. Confirm the project uses Composer and lockfile state is intentional.
2. Run `composer audit` against the current dependency set.
3. Triage findings by package, affected version, fixed version, and runtime exposure.
4. Prefer targeted `composer update vendor/package` when safe.
5. Document unresolved advisories with reason, owner, and expiry.

## Outputs

- Composer audit command and results
- PHP dependency vulnerability triage
- Upgrade or mitigation recommendations
- CI setup notes

## Documentation

- [Composer audit command](https://getcomposer.org/doc/03-cli.md#audit)
- [Security tooling setup](../../docs/security-tooling-setup.md)
