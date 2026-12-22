---
name: epic-reengineering-analysis
description: The epic analysis for re-engineering epics — epics that change how existing behaviour works internally, typically for performance, while preserving externally observable behaviour. Run before the first task in such an epic. Establishes the epic-wide problem, measure, baseline and target, the behaviour and contracts that must not change, and the shared deployment and caching context, and checks that the Jira breakdown covers measurement, characterization and rollout as well as the change itself. Feature epics use epic-analysis.
workflow: epic-initiation
---

# Epic Re-engineering Analysis

Follow the shared conventions in `development-workflow-conventions.md`. The rules on confirmed paraphrase, the distinction between a hedge and an honest gap, the outcome vocabulary, the write scope, and the read-only repository constraint are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Establish, once per re-engineering epic, the reference points every task in it shares: what is being improved, how it is measured, where it stands now, what counts as success, and what must stay the same. Each task's `goal-framing` inherits these rather than re-asking them, and frames only its own slice.

The feature questions in `epic-analysis` assume new behaviour with acceptance criteria and a known design. A re-engineering epic usually has neither: its success is a measured improvement and its route is found by exploration. Asking feature questions of it produces guesses.

The skill is adversarial in the same way as `epic-analysis`. It never decides the epic's aims or breakdown, and never creates, edits, splits, moves or closes a Jira ticket.

## Inputs

As for `epic-analysis`: the epic and every child ticket through the Atlassian MCP, the linked framing document, the shared configuration in `workflows/assisted-development/WORKFLOW.md`, the application documentation set, the repository (read-only), and any prior `specs/<epic-key>/epic-context.md`.

## Detection Logic

### Phase 0 — Preflight and setup

1. Run Phase 0 of `epic-analysis` unchanged: preflight, epic key, engineer identity, re-run check.

### Phase 1 — Retrieve and gate the epic

2. Retrieve the inputs and run the gate checks. E1, E3, E4 and E5 are those of `epic-analysis`. E2 is replaced:

| ID | Check | Pass condition |
|---|---|---|
| E2-R | Improvement measurable | The epic names a metric, or states that establishing one is part of the epic. |

3. Record via `jira-worklog` against the epic (`step=epic-gate`).

### Phase 2 — Goal and shared context

4. Work through R-G (goal) and then R-C (shared context), one question at a time, with the acceptable-answer, rejection-pattern, follow-up limit and paraphrase-confirmation rules of `task-analysis` Phase 3.
5. Answers are **epic-scoped**: the default for every task, with per-ticket exceptions recorded by key.
6. "We have no measure yet" and "we don't have a baseline yet" are honest gaps, never challenged. They are recorded as open items, and the breakdown review then checks a ticket holds the work to establish them.
7. Record via `jira-worklog` (`step=epic-goal` and `step=epic-context`).

### Phase 3 — Breakdown review

8. Build a coverage map of the epic's target and constraints against child tickets.
9. Present as observations and questions, never conclusions:
	- **Measurement work** — no ticket establishes the measure, harness or baseline where R-G2 or R-G3 is open.
	- **Characterization** — the hot paths in R-C1 have no ticket, or no time in a ticket, for capturing current behaviour first.
	- **Uncovered target** — part of the target no ticket moves.
	- **Hidden feature work** — a child ticket that changes externally observable behaviour; it should be split out and run through `feature-development`.
	- **Hidden structural work** — a child ticket that only moves code; it may be cheaper through `structural-refactor`.
	- **Rollout and reversal** — no ticket holds the flag, staged rollout, monitoring or rollback the R-C answers imply.
	- **Ordering** — tickets whose measurements depend on one another but are not linked.
10. Handle confirmed observations as proposals exactly as `epic-analysis` steps 15–16. Record via `jira-worklog` (`step=epic-breakdown`).

### Phase 4 — Routing, summary and output

11. Route gaps as in `epic-analysis` step 18. Write `specs/<epic-key>/epic-context.md` per the output template of `epic-analysis`, with `Epic-Type: re-engineering`, the `## Aims` section replaced by `## Goal` (R-G answers), and `## Shared Context` holding the R-C answers.
12. Determine the terminal outcome as in `epic-analysis` step 20. An open measure or baseline does not block where a ticket holds the work to establish it.
13. Record via `jira-worklog` (`step=summary`), and tell the engineer each task should enter through `assisted-development`; most will be routed to `re-engineering`, whose `goal-framing` inherits these answers.

## Developer Questions

### R-G — Goal

| ID | Question | A good answer includes | Structured | Inherited by |
|---|---|---|---|---|
| R-G1 | What is slow or poor today, observed where and by whom? | A specific symptom with a source, not "performance". | | `goal-framing` problem |
| R-G2 | How is it measured — metric, tool, environment, workload? | A named, repeatable measure, or an honest "none yet". | ✓ | `goal-framing` measure |
| R-G3 | What is the baseline now, and when and where was it taken? | A number with commit, environment and date, or an honest "none yet". | ✓ | `goal-framing` baseline |
| R-G4 | What counts as success for the epic? | A target number, or "measurably better" with the margin that counts. | ✓ | `goal-framing` target |
| R-G5 | What is explicitly out of scope? | Named exclusions, or a reasoned statement that none need stating. | | |

### R-C — Shared context

| ID | Question | A good answer includes | Structured | Inherited by |
|---|---|---|---|---|
| R-C1 | Which hot paths and load-sensitive areas does the epic touch, and is any on the respondent completion path? | Each named, with per-ticket exceptions by key. | ✓ | `goal-framing` hot paths; `characterization-capture` priority |
| R-C2 | Which behaviour, API contracts, event schemas and shared data structures must not change? | Each named, or "all externally observable behaviour" with the consumers. | ✓ | `goal-framing` constraints |
| R-C3 | Does anything need to be deployed, migrated or backfilled in a particular order? | The ordering by ticket key, or none with the reason. | ✓ | `change-intake` |
| R-C4 | How is the change rolled out and reversed — flag, staged rollout, monitoring? | The mechanism and who controls it, or none with the reason. | ✓ | `convergence` |
| R-C5 | Is caching expected to be part of the answer? | Yes or no. Where yes, a reminder of the Redis rule: cache only, every value reconstructible from an authoritative store. | ✓ | `convergence` caching |

## Acceptance Criteria

- No epic-scoped answer is recorded without the engineer's confirmed paraphrase.
- R-G2, R-G3 and R-C2 are always asked.
- No ticket is created, edited, linked, moved or closed by the skill.
- The output file is the only repository file written.
