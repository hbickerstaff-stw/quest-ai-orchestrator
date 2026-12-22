---
name: refactor-review
description: Run before every pull request on a ticket in the structural-refactor workflow. Checks deterministically that behaviour is unchanged — captured characterization tests untouched and passing, no public contract changes, migrations that move structure not data — and that new wiring is consistent, then asks whether agent-written code was read in full. Never blocks the pull request; unresolved points are made visible for code review.
workflow: structural-refactor
---

# Refactor Review

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions. The finding format, tone, follow-up rules, outcomes and `at-review-attention` label are those of `implementation-review`; this skill replaces only its checks and standing questions.

## Goal

Confirm the refactor was structural. Clean structural changes generate no questions.

## Inputs

- The ticket key, passed by the workflow.
- `specs/<ticket-key>/change-intake.md` including the structural narrative, and `specs/<ticket-key>/characterization.md`.
- Git, read-only: the change set of the branch against `git.base_branch`.
- Any `step=handover` comment, in which case only the completed structural part is reviewed.

## Checks

| Id | Check | Method |
|---|---|---|
| RR1 | Captured characterization tests unchanged | SHA-256 of each recorded file equals the recorded hash |
| RR2 | Captured characterization tests pass | Run the `Characterization` tests for the affected areas on the branch |
| RR3 | No public contract or signature change | Compare public types and members in the change set against the base |
| RR4 | Migrations move structure, not data | Inspect new migrations for data statements; confirm a rollback path is stated in the intake |
| RR5 | Wiring present and consistent | Every new `DbContext`, connection and service in the narrative has a matching registration and configuration |

A failing RR1–RR4 is a **needs discussion** finding and the engineer is reminded that `refactor-handover` exists.

## Sequence

1. Run RR1–RR5 and present the overview: which ran, which were not applicable, and the findings. Record via `jira-worklog` (`step=checks`).
2. Ask **SQ2**: *"Which parts of this change were written mainly by an agent, and have you read those parts in full?"* Recorded factually.
3. Discuss each needs-discussion finding as `implementation-review` does, ending in `justified`, `changed`, `withdrawn` or `unresolved`.
4. Record via `jira-worklog` (`step=review`, `outcome=complete`, or `open` with the `at-review-attention` label).

## Outputs

- `step=checks` and `step=review` Jira comments; the `at-review-attention` label where any finding is unresolved.
