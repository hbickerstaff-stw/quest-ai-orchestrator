---
name: reengineering-review
description: Run before every pull request on a ticket in the re-engineering workflow. Checks that the improvement is measured against the recorded baseline, that behaviour is unchanged by the captured characterization tests, that the chosen approach lives on the branch in checkable form, and that experiment residue is gone, then asks the two standing questions. Never blocks the pull request; unresolved points are made visible for code review.
workflow: re-engineering
---

# Re-engineering Review

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions. The finding format, tone, follow-up rules, outcomes and `at-review-attention` label are those of `implementation-review`; this skill replaces only its checks.

## Inputs

- The ticket key, passed by the workflow.
- `specs/<ticket-key>/goal.md`, `exploration.md`, `convergence.md` and `characterization.md`.
- Git, read-only: the change set of the branch against `git.base_branch`.
- The performance and caching rules in `implementation-review`'s `references/architecture-rules.md`.

## Checks

| Id | Check | Method |
|---|---|---|
| ER1 | Improvement measured against the baseline | A final measurement with the baseline's measure, environment and workload, with evidence |
| ER2 | Captured characterization tests unchanged | SHA-256 of each recorded file equals the recorded hash |
| ER3 | Captured characterization tests pass | Run the `Characterization` tests for the affected areas on the branch |
| ER4 | Approach on the branch in checkable form | Every element of `convergence.md` is in code or migrations; a change made only outside them (for example an index added in a console) is a finding |
| ER5 | Experiment residue removed | Residue listed in `exploration.md` — flags, benchmarks, debug code, abandoned paths — is absent from the change set |
| ER6 | Performance and caching rules | The relevant rules from `architecture-rules.md`, including the Redis cache-only rule |

## Sequence

1. Run ER1–ER6 and present the overview. Record via `jira-worklog` (`step=checks`).
2. Ask **SQ1** — *"Which part of this change are you least confident about, and why?"* — and **SQ2** — *"Which parts of this change were written mainly by an agent, and have you read those parts in full?"*
3. Discuss each needs-discussion finding as `implementation-review` does, ending in `justified`, `changed`, `withdrawn` or `unresolved`.
4. Record via `jira-worklog` (`step=review`, `outcome=complete`, or `open` with the `at-review-attention` label).

## Outputs

- `step=checks` and `step=review` Jira comments; the `at-review-attention` label where any finding is unresolved.
