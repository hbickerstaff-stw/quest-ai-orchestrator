---
name: application-documentation
description: Build and maintain an accurate, developer-verified record of an application - its purpose, structure, data, functionality, and risk posture - written to a resolved documentation root alongside any existing hand-written documentation.
skills:
  - documentation-intake
  - tech-stack-fingerprinting
  - infrastructure-detection
  - dependency-inventory
  - application-context-interview
  - project-structure-analysis
  - database-documentation
  - external-service-dependencies
  - functional-area-mapping
  - design-pattern-documentation
  - testing-documentation
  - performance-documentation
  - security-documentation
---

# Application Documentation

## Purpose

Produce a documentation set that both engineers and agents can rely on: what the application is for, how it is built, what data it holds, what it actually does, and where its risks sit.

The workflow's value comes from combining two sources that neither alone provides. Code gives structure, and the developer gives intent, history, and volume context. A finding without intent is noise, and intent without a code trace is unverifiable. Every skill is built around holding both.

Order matters. The developer's account is captured before structural analysis so their framing is not anchored by what the agent has already inferred, and the functional area map exists before testing, performance, and security so those skills have a real unit of analysis rather than a repository-wide scan.

## Use When

- An application has no current documentation, or documentation that is known to be out of date.
- An engineer or agent needs to work on an unfamiliar application and there is no reliable starting point.
- A structural, schema, or functional change has made an existing documentation set inaccurate.
- Outstanding functional areas from a previous run are ready to be resolved.

Do not run the full sequence to answer a single narrow question. Several skills are independently invocable; see `## Modes`.

## Model Requirements

Run this workflow on a frontier-class model — Claude Opus or equivalent. This is a requirement, not a preference.

The workflow holds context across a large number of files and across skills that run in separate sessions: an interview answer given in Phase 3 has to inform a security finding in Phase 5, and a functional area traced from entry point to database spans projects, configuration, and schema simultaneously. Smaller or faster models lose that thread. The failure is quiet rather than obvious — plausible documentation that no longer reflects the application, which is worse than no documentation at all.

The interview skills also depend on judgement the model has to exercise unprompted: recognising a hedged answer, choosing the narrower follow-up, and paraphrasing an answer without overstating it. A model that cannot do this reliably will produce a document that reads well and cannot be acted on.

## Modes

**Full run.** The complete sequence in order, for an application being documented for the first time. Expect this to span more than one session, since three of the skills are genuine interviews rather than scans.

**Incremental run.** Re-runs a subset against an existing documentation set. The skills carry their own re-run frequency guidance, and `functional-area-mapping` begins by offering to resolve items carried forward in `outstanding.md`. Skills that write once, such as `project-structure-analysis` and `application-context-interview`, are not repeated unless the application has materially changed.

**Scan-only run.** The non-interactive skills only: `tech-stack-fingerprinting`, `infrastructure-detection`, and `dependency-inventory`. Useful for refreshing time-sensitive data, particularly vulnerability findings, without occupying a developer. It produces no functional, performance, or security documentation, and must not be presented as a full run.

## Sequence

Before each numbered step, run `python .agentic/bin/verify-definitions.py --workflow application-documentation --stage <step-name>`. Exit `0` means proceed. Any other exit code means stop, show the output verbatim, and neither continue nor repair the definitions in place.

### Phase 1 — Intake

1. `documentation-intake` — Resolves the documentation root, inventories existing hand-written documentation, and agrees an integration strategy. Runs only when a `documentation/` or `docs/` directory already exists. Every later skill depends on its resolved output path.

### Phase 2 — Scan

2. `tech-stack-fingerprinting` — Languages, frameworks, and runtime versions from manifests and container files. No developer input.
3. `infrastructure-detection` — Compose services classified as application, infrastructure, or sidecar. Sidecars are flagged for justification.
4. `dependency-inventory` — Dependency catalogue plus a Trivy scan, with raw CVE and severity data preserved.

### Phase 3 — Structure

5. `application-context-interview` — The developer's own account of purpose, role, health, and trajectory. Deliberately runs before any structural analysis is shared with them, and must not be influenced by code inspection or organisational context.
6. `project-structure-analysis` — Per-project purpose verified against file contents, per-project READMEs, and the master index. Consumes the interview output as interpretive context.
7. `database-documentation` — Schema, indexes with migration provenance, and developer-provided table growth expectations, documented per connection.
8. `external-service-dependencies` — External integration points from configuration, plus the integration points and critical dependencies a scan cannot reveal.

### Phase 4 — Functionality

9. `functional-area-mapping` — Functional areas discovered conversationally and traced from entry point to database. The pivot of the workflow: everything in Phase 5 is scoped by its output.

### Phase 5 — Analysis

10. `design-pattern-documentation` — Patterns with developer-confirmed justification, plus the mandatory .NET dependency injection and entry point checks.
11. `testing-documentation` — Coverage per functional area, distinguishing tests that exist from tests that assure.
12. `performance-documentation` — Performance characteristics and risks per functional area, triaged by respondent involvement, table growth, and reported incidents.
13. `security-documentation` — Authentication, authorisation, sensitive data handling, and anomalies, each flagged and individually justified.

## Outputs

Written to the documentation root resolved by `documentation-intake`, or to `documentation/` by convention where no intake was required.

```text
index.md                              master index, created by project-structure-analysis
documentation-intake.md               intake only
tech-stack.md
infrastructure.md
dependencies.md
application-description.md
architecture.md
external-dependencies.md
testing.md
performance.md
security.md
database/<connection>/definitions.md
database/<connection>/indexes.md
database/<connection>/particularities.md   optional; written only when non-vanilla ORM usage exists
functional-areas/<area>.md
functional-areas/coverage-map.md
functional-areas/outstanding.md
architecture-patterns/<pattern>.md
architecture-patterns/dependency-injection.md
architecture-patterns/entry-point.md
```

Additionally, `<ProjectPath>/README.md` per project, written by `project-structure-analysis` and never overwriting an existing hand-written README.

## State Between Runs

- `documentation-intake.md` — written by `documentation-intake`; read by every skill to resolve its write path and to find hand-written sources worth drawing on.
- `functional-areas/outstanding.md` — written and pruned by `functional-area-mapping`; read at the start of each of its subsequent runs. Items keep their original first-flagged date so the age of a gap stays visible. Also read by `testing-documentation`, `performance-documentation`, and `security-documentation`, which record an unresolved area as not assessable rather than analysing it speculatively.
- `index.md` — created by `project-structure-analysis` with placeholder sections, then appended to by each later skill. An incomplete run is visibly incomplete rather than silently partial.
- `application-description.md` — written once, read as interpretive context by every Phase 3 to 5 skill. Never retroactively edited when a later skill contradicts it; the contradiction is recorded by the skill that found it.

## Conventions

All skills follow `docs/documentation-workflow-conventions.md`, which is the single source of truth for output root resolution, the never-overwrite rule for hand-written content, file front matter, the no-findings-still-writes-a-file rule, flag-and-justify, the no-ambiguous-answers rule, how developer answers are recorded, and index maintenance. Skills link to it rather than restating it.

Organisational context, where present under `context/`, is opt-in and interpretive only. It is never used to pre-empt, lead, or answer a developer question, and is applied only to cross-check recorded answers after the fact.

## Deferred

- Skill 5 of the original requirements was intentionally removed. The numbering gap in the source requirements is deliberate and not an omission.
- Bootstrap-pack propagation of this workflow into target repositories is manual for now.
- Developer acknowledgement of high-severity vulnerability findings is not yet required by `dependency-inventory`; findings are informational at this stage.
- No skill performs remediation. `dependency-inventory` does not suggest version bumps, and `security-documentation` does not remove committed secrets. Both document only.
- Runtime and infrastructure configuration outside the repository is out of scope throughout, and skills record where that limits their conclusions.
