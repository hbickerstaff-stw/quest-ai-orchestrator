---
name: convergence
description: Run in the re-engineering workflow once exploration has produced an approach to build. Records the chosen approach, its evidence against the baseline and the rejected alternatives, and asks the hot-path, load-profile and caching questions that only make sense once the approach is known. Feeds adr where the significance test is met.
workflow: re-engineering
---

# Convergence

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Turn exploration into a decision with evidence, before the approach is built properly on the ticket branch.

## Inputs

- The ticket key, passed by the workflow.
- `specs/<ticket-key>/goal.md` and `specs/<ticket-key>/exploration.md`.
- The repository and the application documentation set, read-only.

## Sequence

1. **Chosen approach.** Ask the engineer to name it and the exploration entries it rests on.
2. **Evidence.** Compare the kept entries' measurements with the baseline in `goal.md`. Where the evidence does not reach the target, ask whether the target changes or exploration continues; the engineer decides.
3. **Rejected alternatives.** List the dropped entries with their reasons and ask whether any alternative was considered but not tried.
4. **Hot path and load.** Ask how the approach behaves under the peak load profile of the hot paths named in `goal.md`, and what degrades first.
5. **Caching.** Where the approach caches, confirm the Redis rule: Redis is a cache only — never a database, queue, session store, lock service or source of truth — and every cached value is reconstructible from an authoritative store. Ask for the invalidation and the behaviour on a cold cache.
6. **Constraints.** Confirm the constraints in `goal.md` still hold.
7. Play the decision back as confirmed paraphrase and write `specs/<ticket-key>/convergence.md`.
8. Run `adr`'s significance test on the decision. Where an ADR is required, the workflow runs `adr` next.
9. Record via `jira-worklog` (`step=convergence`, `outcome=complete`, or `blocked` where a question is `open`).

## Outputs

- `specs/<ticket-key>/convergence.md` — approach, evidence, rejected alternatives, load and caching answers.
- A `step=convergence` Jira comment.
