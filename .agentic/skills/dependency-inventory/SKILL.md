---
name: dependency-inventory
description: Catalogue application dependencies and versions, record vulnerabilities from a Trivy scan without paraphrasing severity data, and flag known legacy or deprecated patterns.
workflow: application-documentation
---

# Dependency Inventory

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Catalogue dependencies and versions, flag vulnerabilities via Trivy, and flag known legacy or deprecated patterns. This skill documents; it does not remediate.

## Inputs

- Package manifests and lock files appropriate to the stack.
- The Trivy CLI, available in the execution environment.
- `tech-stack.md`, to determine which ecosystems are in scope.

## Detection Logic

1. Extract the full dependency list with resolved versions from the manifest and lock file appropriate to each stack found:
   - .NET: `packages.lock.json` where present, otherwise `*.csproj` package references.
   - PHP: `composer.lock`, falling back to `composer.json` when no lock file exists.
   - Frontend: `package-lock.json`, `yarn.lock`, or `pnpm-lock.yaml`.
   - Other ecosystems as identified by `tech-stack.md`.
   Record direct and transitive dependencies distinctly where the lock file makes the distinction available.
2. Run `trivy fs --scanners vuln <repo-path>`, or the filesystem scan mode appropriate to the environment. Parse the JSON output for CVE identifier, severity, affected package, installed version, and fixed version where available.
3. Preserve Trivy's raw severity and CVE data exactly. Do not paraphrase, aggregate, or summarise findings into a count or a general statement.
4. Scan source code and manifests for known legacy and deprecated patterns:
   - **gRPC**: presence of `Grpc.*` NuGet packages, `.proto` files, or a `grpc` dependency in `composer.json` or `package.json`.
   This list is extensible. Add patterns over time rather than treating the current list as complete.
5. Do not attempt to auto-remediate or suggest version bumps. This skill documents, it does not fix.
6. Record the Trivy version used and the scan date, since vulnerability data is time-sensitive and a finding is only meaningful relative to when the database was current.

## Developer Questions

None required for the base inventory, the vulnerability findings, or the legacy pattern flags. These are informational at this stage.

This may evolve to require developer acknowledgement of high-severity findings. Until then, this skill does not block on developer input.

## Output Template

Written to `<resolved-root>/dependencies.md`.

```
Generated: <date>
Skill: dependency-inventory
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Dependencies

## Scan Metadata
- Trivy version: <version>
- Scan date: <date>
- Scan command: <command as executed>

## Inventory
| Package | Version | Ecosystem | Direct/Transitive |
|---|---|---|---|

## Vulnerabilities (via Trivy)
| Package | Installed | CVE | Severity | Fixed Version |
|---|---|---|---|---|

<or "No vulnerabilities detected by Trivy as of <scan date>.">

## Legacy / Deprecated Patterns Detected
- gRPC: <found in <files> | Not detected>
```

## Acceptance Criteria

- Trivy is actually invoked, and its raw severity and CVE data is preserved rather than paraphrased or summarised into a general statement such as "some vulnerabilities found".
- Every dependency in the manifest appears in the inventory table, not only those with findings.
- The scan date and Trivy version are recorded, so the age of the vulnerability data is visible.
- No version bump, upgrade path, or remediation is suggested anywhere in the output.
- Every ecosystem identified in `tech-stack.md` has a corresponding inventory section, or an explicit note explaining why it could not be enumerated.

## Edge Cases

- **Trivy is unavailable or fails to run.** Write the file with the vulnerability section recording that the scan could not be completed, the reason, and the command attempted. Never omit the section or imply a clean result. An absent scan is not a passing scan.
- **No lock file exists**, so resolved versions cannot be determined. Record the declared constraints, and note that the inventory reflects constraints rather than resolved versions.
- **A very large transitive dependency tree.** Record all direct dependencies in full. Transitive dependencies may be recorded in full or limited to those with findings, but the choice must be stated in the output rather than left implicit.
- **Vendored or committed dependencies**, such as a checked-in `vendor/` directory. Note that these exist, since they will not appear in a manifest and may not be scanned.
- **Private or internal packages** that Trivy cannot resolve against a public advisory database. Record them in the inventory and note that vulnerability data is unavailable for them.
- **A monorepo with several manifests per ecosystem.** Record inventories per manifest path rather than merging, since versions may legitimately differ between applications.
- **Trivy reports a finding with no fixed version available.** Record it with the fixed version column reading "None available", which is materially different from an empty cell.

## Frequency

Cheap to re-run. Suitable for re-running on most workflow invocations, not only structural ones. Vulnerability data ages quickly, so a recent scan date matters more here than in other skills.
