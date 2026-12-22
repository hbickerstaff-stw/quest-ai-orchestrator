# Security Tooling Setup

This document defines the approved security, privacy, and spec tooling strategy for reusable agentic repository configuration.

## Tool Policy

Do not embed scanner binaries in this repository.

Target repositories may use only tools that can be kept self-contained under ignored local folders:

```text
.agentic/tools/
.agentic/cache/
.agentic/reports/
.agentic/venv/
```

Do not require global installs, shell profile edits, admin permissions, or system package manager changes.

## Manager Strategy

- Use `aqua` for standalone cross-platform CLI binaries.
- Use the target repo's `.agentic/venv/` for Python tools.
- Use the project's own package manager only for ecosystem-native audit commands.
- Write reports to `.agentic/reports/`.
- Keep vulnerability databases and scan caches under `.agentic/cache/` where the tool supports it.
- Agents must prefer repo-local executables under `.agentic/` and must not assume security tools are installed on `PATH`.

## Generated Tool Configuration

`agentic-init` generates these files when selected skills require them:

```text
.agentic/aqua/aqua.yaml
.agentic/tools/python-requirements.txt
.agentic/tools/README.md
```

`.agentic/aqua/aqua.yaml` contains aqua-managed CLI tools selected for the target repository. `.agentic/tools/python-requirements.txt` contains Python tools for the target-local `.agentic/venv/`.

Spec Kit is installed separately through target-local `uv`, with executables under `.agentic/tools/bin/`, tool state under `.agentic/tools/uv-tools/`, and cache under `.agentic/cache/uv/`.

The Spec Kit source is pinned to tag `v1.0.6` and uv is explicitly asked for Python 3.11. If a managed interpreter is needed, `UV_PYTHON_INSTALL_DIR` and `UV_PYTHON_CACHE_DIR` keep its installation and download cache under `.agentic/tools/python/` and `.agentic/cache/python/`. Python bin installation and Windows registration are disabled. The initializer itself still supports Python 3.10. Installing the CLI does not initialize or migrate a project's `.specify/` templates.

By default, `agentic-init` installs selected local tooling after writing configuration and runs lightweight tool smoke tests. Use `--skip-install` to write configuration without installing tools. Use `--skip-test-scan` to skip the smoke-test phase.

`agentic-init` bootstraps aqua into the target repository before installing aqua-managed CLI tools. Python tools are installed into the target repository's `.agentic/venv/`. Spec Kit bootstraps `uv` into `.agentic/venv/` before installing the `specify` CLI locally.

The installer explicitly sets `AQUA_CONFIG` to the generated `.agentic/aqua/aqua.yaml` and `AQUA_ROOT_DIR` to `.agentic/tools/aqua`. Set both when running aqua or its proxy executables manually from the target repository: aqua does not automatically discover configuration nested under `.agentic/`. Verification uses aqua's defaults; the installer no longer disables signature, provenance, or attestation checks. Restricted networks must permit the required verification services or installation may fail.

Managed tools use reviewed release pins. aqua is pinned to `v2.62.3`; installation reuses it only if its version matches and validates a staged replacement before replacing an outdated binary. A failed aqua update preserves the previous binary but reports failure rather than silently using the old version. Reinstallation refreshes Python packages to their pins. Install or smoke-test failures produce a nonzero CLI exit code. Smoke tests check tool versions only; they are not full security scans.

## Repo-Local Commands

Use these command locations before trying any global command:

| Tool | Repo-local command |
|---|---|
| OSV-Scanner | `.agentic/tools/aqua/bin/osv-scanner` or `.agentic/tools/aqua/bin/osv-scanner.exe` |
| Trivy | `.agentic/tools/bin/trivy` or `.agentic/tools/bin/trivy.exe` |
| Semgrep | `.agentic/venv/bin/semgrep` or `.agentic/venv/Scripts/semgrep.exe` |
| pip-audit | `.agentic/venv/bin/pip-audit` or `.agentic/venv/Scripts/pip-audit.exe` |
| Spec Kit | `.agentic/tools/bin/specify` or `.agentic/tools/bin/specify.exe` |
| OWASP Dependency-Check | `.agentic/tools/dependency-check/dependency-check/bin/dependency-check.sh` or `.agentic/tools/dependency-check/dependency-check/bin/dependency-check.bat` |

`npm audit`, `composer audit`, and `dotnet package list --vulnerable` intentionally use the target project's own package manager/runtime.

## Approved Tool Matrix

| Tool | Use When | Manager |
|---|---|---|
| Spec Kit | Always | target-local `uv` bootstrapped through `.agentic/venv/` |
| OSV-Scanner | Always where applicable | `aqua` |
| Trivy | Always where applicable | pinned GitHub release under `.agentic/tools/bin/` |
| Semgrep | Always for security, privacy, and source-pattern checks | `.agentic/venv/` |
| pip-audit | Python projects only | `.agentic/venv/` |
| npm audit | Node/npm projects only | Project npm |
| Composer audit | PHP/Composer projects only | Project Composer |
| .NET package vulnerability audit | .NET projects only | Project .NET SDK |
| OWASP Dependency-Check | Web-related projects and Java/Maven projects | local unpack under `.agentic/tools/` |

## Omitted Tools

Dedicated secret and PII scanners are omitted for now. Use Semgrep rules for initial secret, privacy, and data leakage checks.

## OSV-Scanner

Use OSV-Scanner for ecosystem vulnerability checks across supported manifests, lockfiles, and SBOMs.

Documentation:

- https://google.github.io/osv-scanner/
- https://google.github.io/osv-scanner/installation/

Typical usage:

```bash
.agentic/tools/aqua/bin/osv-scanner scan source -r .
```

## Trivy

Use Trivy for broad filesystem, dependency, container image, IaC, Kubernetes, SBOM, and secret scanning.

Documentation:

- https://trivy.dev/docs/latest/guide/

Typical usage:

```bash
.agentic/tools/bin/trivy fs .
.agentic/tools/bin/trivy image example/image:tag
.agentic/tools/bin/trivy config .
```

The managed native binary is pinned to `v0.74.0`. The `dockers_v2` change in Trivy 0.72 affects Trivy's published container image tags, not Docker authentication configuration or these native CLI commands. If a separate CI workflow uses a Trivy scanner image with an architecture suffix such as `:0.x.y-amd64`, migrate to the plain version tag (for example `aquasec/trivy:0.74.0`) and let the runtime select the architecture. See [the upstream migration](https://github.com/aquasecurity/trivy/pull/10783).

## Semgrep

Use Semgrep for static analysis and code-level security rules.

Documentation:

- https://docs.semgrep.dev/
- https://docs.semgrep.dev/getting-started/quickstart

Typical usage:

```bash
.agentic/venv/bin/semgrep scan --config auto
```

## OWASP Dependency-Check

Use OWASP Dependency-Check when NVD-backed dependency CVE analysis is required.

Documentation:

- https://owasp.org/www-project-dependency-check/
- https://github.com/dependency-check/DependencyCheck

Maven plugin documentation:

- https://jeremylong.github.io/DependencyCheck/dependency-check-maven/

Typical Maven usage:

```bash
.agentic/tools/dependency-check/dependency-check/bin/dependency-check.sh --scan .
```

The first run can be slow because the tool downloads and processes vulnerability data.

### Dependency-Check 13 Migration

The local CLI is pinned to `v13.0.0` and requires Java 11+ (unchanged from the previous supported release). Java, API credentials, external databases, and build plugins are not installed or migrated by `agentic-init`.

Version 13 removes deprecated configuration and integration options, including Nexus V2 Search. Custom invocations must replace these old CLI spellings:

| Removed option | Supported replacement |
|---|---|
| `--disableRetireJS` | `--disableRetireJs` |
| `--retirejsFilter` | `--retireJsFilter` |
| `--retirejsFilterNonVulnerable` | `--retireJsFilterNonVulnerable` |

The built-in installer/version check and documented `--scan` command use supported options. Review custom properties, plugins, suppression files, and external database compatibility separately before rollout; do not purge shared vulnerability data automatically. See [the removed options](https://github.com/dependency-check/DependencyCheck/pull/8691) and [release notes](https://github.com/dependency-check/DependencyCheck/releases/tag/v13.0.0).

## pip-audit

Use pip-audit for Python dependency vulnerability checks.

Documentation:

- https://pypi.org/project/pip-audit/

Typical usage:

```bash
.agentic/venv/bin/pip-audit -r requirements.txt
.agentic/venv/bin/pip-audit --format json --output .agentic/reports/pip-audit.json
```

## npm audit

Use npm audit for npm-managed JavaScript and TypeScript projects.

Documentation:

- https://docs.npmjs.com/cli/v10/commands/npm-audit/

Typical usage:

```bash
npm audit
npm audit --audit-level=high
```

Review `npm audit fix --force` carefully because it may introduce breaking changes.

## Composer audit

Use Composer audit for PHP Composer-managed dependencies.

Documentation:

- https://getcomposer.org/doc/03-cli.md#audit

Typical usage:

```bash
composer audit
composer audit --format=json
```

## Maven Dependency-Check

Use the OWASP Dependency-Check Maven plugin for Java Maven projects.

Documentation:

- https://jeremylong.github.io/DependencyCheck/dependency-check-maven/

Typical usage:

```bash
mvn org.owasp:dependency-check-maven:check
```

For CI, set explicit thresholds and report paths in the Maven plugin configuration.

## .NET Package Vulnerability Audit

Use .NET and NuGet package audit features for .NET projects.

Documentation:

- https://learn.microsoft.com/en-us/nuget/concepts/auditing-packages
- https://learn.microsoft.com/en-us/dotnet/core/tools/dotnet-package-list

Typical usage:

```bash
dotnet package list --vulnerable
dotnet package list --vulnerable --include-transitive
```

Use the command form supported by the target SDK version.
