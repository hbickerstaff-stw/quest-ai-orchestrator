---
name: structural-refactor
parent: assisted-development
description: The assisted-development route for structural refactors — moving code, namespaces, project boundaries and tables without changing behaviour. A lightweight sequence that pins current behaviour with characterization tests, records what moves where, and checks deterministically that behaviour is unchanged, handing over to re-engineering on a new linked ticket when the work stops being structural.
skills:
  - jira-worklog
  - change-intake
  - characterization-capture
  - structural-narrative
  - refactor-handover
  - documentation-update
  - change-summary
  - refactor-review
---

# Structural Refactor

A sub-workflow of `assisted-development`. Entered through that workflow's routing step when the engineer chooses a structural refactor. The prerequisites, epic context rule, shared configuration and hash gate in `workflows/assisted-development/WORKFLOW.md` apply here and are not restated.

## Purpose

Give structural work a cost proportionate to its risk. Moving a logging table, its models and its writer repository into a new project with its own `DbContext` is roughly an hour by hand; the feature interrogation would cost more than the change. The risk in such work is an unintended behaviour change, so this workflow pins behaviour first and checks it last, and asks questions only about the elements that genuinely go wrong: context wiring, connections, migrations and dependency injection.

`task-analysis` and Spec Kit are not used. Dropped deliberately: exhaustive file and dependency lists, generic risk interrogation, hot-path and load-profile questions.

## Use When

- Code, namespaces, projects or tables are being moved or split, and no externally observable behaviour is meant to change.

Do not use it when behaviour, contracts or performance characteristics are meant to change; choose `feature-development` or `re-engineering` at routing.

## Prerequisites

Those of `workflows/assisted-development/WORKFLOW.md`, in full. The hash gate runs with this workflow's name:

```text
python .agentic/bin/verify-definitions.py --workflow structural-refactor --stage <step-name>
```

It checks this workflow, every skill it declares, the parent `assisted-development` definition, and the shared docs.

## Sequence

Every step is recorded through `jira-worklog`.

1. `change-intake` — purpose, with explicit confirmation that no behaviour changes; deployment stage of the touched code; affected areas; migration rollback safety.
2. `characterization-capture` in `baseline` mode — pin the affected areas' current behaviour and record test file hashes.
3. `structural-narrative` — what moves where; questions only on risky elements.
4. *Implementation.* At any point the engineer may stop and run `refactor-handover`. The workflow prompts for it, without deciding, when a captured test file's hash changes, a captured test fails, a public signature or contract changes, or a migration changes or moves data.
5. `documentation-update`, then `change-summary`.
6. `refactor-review` before every pull request.

After a handover, steps 5 and 6 still run on the completed structural part, so it remains reviewable on its own; the remaining work continues on the new linked ticket through `re-engineering`.

## Outputs

```text
specs/<ticket-key>/change-intake.md      intake and structural narrative
specs/<ticket-key>/characterization.md   captured tests and their SHA-256 hashes
<test project>/...                        new tagged Characterization tests, committed by the engineer
```

Jira comments for each step, and the `at-review-attention` label where a review finding is unresolved.

## State Between Runs

Each skill resumes from its output file and its last `jira-worklog` comment. A `step=handover` comment marks the ticket as handed over; later runs review only the completed structural part.

## Configuration

No values of its own. Shared values live in `workflows/assisted-development/WORKFLOW.md`.
