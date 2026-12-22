---
name: re-engineering
parent: assisted-development
description: The assisted-development route for re-engineering — changing how something works internally, almost always for performance, while preserving externally observable behaviour. Frames the goal and baseline, pins behaviour with characterization tests, logs experiments wherever they happen, converges on an evidenced approach, and reviews the result against the baseline.
skills:
  - jira-worklog
  - change-intake
  - goal-framing
  - characterization-capture
  - exploration-log
  - convergence
  - adr
  - documentation-update
  - change-summary
  - reengineering-review
---

# Re-engineering

A sub-workflow of `assisted-development`. Entered through that workflow's routing step when the engineer chooses re-engineering, or for a ticket created by a structural refactor's handover. The prerequisites, epic context rule, shared configuration and hash gate in `workflows/assisted-development/WORKFLOW.md` apply here and are not restated.

## Purpose

Re-engineering often starts without a known implementation path, so asking for one up front, as feature analysis does, produces guesses. This workflow asks instead for the problem, its measure and a baseline, lets the engineer explore, and records the evidence that led to the chosen approach.

## Use When

- Internal behaviour is changing, typically for performance, and externally observable behaviour and contracts are meant to stay the same.
- A ticket was created by a structural refactor's handover.

## Prerequisites

Those of `workflows/assisted-development/WORKFLOW.md`, in full. The hash gate runs with this workflow's name:

```text
python .agentic/bin/verify-definitions.py --workflow re-engineering --stage <step-name>
```

It checks this workflow, every skill it declares, the parent `assisted-development` definition, and the shared docs.

## Sequence

Every step is recorded through `jira-worklog`.

1. `change-intake` — purpose, deployment stage of the touched code, affected areas, migration rollback safety. Pre-filled from a handover record where one exists.
2. `goal-framing` — problem, measure, the baseline measured now, target and constraints.
3. `characterization-capture` in `baseline` mode, giving priority to the hot paths named in the goal.
4. `exploration-log` — once per experiment, wherever it was tried. Entries are engineer-reported.
5. `convergence` — chosen approach, evidence against the baseline, rejected alternatives, load and caching questions.
6. `adr` — where convergence meets the significance test.
7. *Implementation* on the ticket branch. Spec Kit is optional, for a large converged approach.
8. `documentation-update`, then `change-summary`.
9. `reengineering-review` before every pull request.

Exploration and convergence may repeat: if the evidence does not reach the target, the engineer may return to exploration.

## Outputs

```text
specs/<ticket-key>/change-intake.md      intake
specs/<ticket-key>/goal.md               problem, measure, baseline, target, constraints
specs/<ticket-key>/characterization.md   captured tests and their SHA-256 hashes
specs/<ticket-key>/exploration.md        engineer-reported experiments
specs/<ticket-key>/convergence.md        chosen approach and evidence
```

Jira comments for each step, any ADR written by `adr`, and the `at-review-attention` label where a review finding is unresolved.

## State Between Runs

Each skill resumes from its output file and its last `jira-worklog` comment. Exploration entries accumulate across sessions.

## Configuration

No values of its own. Shared values, including the `adr` block and the hot-path service list, live in `workflows/assisted-development/WORKFLOW.md`.
