---
name: exploration-log
description: Run in the re-engineering workflow once per experiment, wherever it was tried — a throwaway branch, the ticket branch, a database console, a profiler or outside the IDE. Records the idea, where it was tried, what was measured against the baseline, and whether it was kept or dropped and why, so the path to the chosen approach survives.
workflow: re-engineering
---

# Exploration Log

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Keep the evidence from exploration. Rejected ideas are as valuable as the chosen one: they stop the next engineer repeating them.

The agent cannot verify experiments it did not see. Every entry is marked *engineer-reported*; the agent organizes it and challenges gaps, but never states a result as confirmed.

## Inputs

- The ticket key, passed by the workflow.
- `specs/<ticket-key>/goal.md`, for the measure and baseline.
- Optional supporting evidence supplied by the engineer: query plans, timings, index definitions, profiler snapshots.

## Sequence

Repeat for each experiment the engineer reports:

1. **Idea.** What was tried and why it might help.
2. **Where.** Throwaway branch, ticket branch, database console, profiler, or elsewhere; with the branch or commit where one exists.
3. **Measured.** The result with the same measure as the baseline. A different measure, environment or workload is challenged: the comparison is not like for like until it is explained.
4. **Outcome.** `kept`, `dropped` or `inconclusive`, with the reason.
5. **Residue.** Anything left behind — a flag, a benchmark, debug code, an index added in a console — so `reengineering-review` can check it is removed or brought into code.
6. Play the entry back as confirmed paraphrase and append it to `specs/<ticket-key>/exploration.md` as `E1`, `E2`, ….
7. Record via `jira-worklog` (`step=experiment`, `outcome=pass`) with the entry id.

## Outputs

- `specs/<ticket-key>/exploration.md` — numbered, engineer-reported entries with any attached evidence.
- A `step=experiment` Jira comment per entry.
