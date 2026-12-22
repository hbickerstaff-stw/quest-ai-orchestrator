---
name: goal-framing
description: Run first on every ticket in the re-engineering workflow, in place of task-analysis. Frames what is slow or poor, how it is measured, the baseline measured now, the target, and the constraints that must hold — behaviour and contracts preserved — so exploration has a fixed reference point even when the implementation path is unknown.
workflow: re-engineering
---

# Goal Framing

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Re-engineering often starts without a known solution. What must be known is the problem, how it is measured, where it stands now, and what "better" means. Without a baseline taken before any change, no later improvement can be shown.

## Inputs

- The ticket key, passed by the workflow.
- Through the Atlassian MCP: the ticket, and any `step=handover` comment from `refactor-handover`, which is the starting point where present.
- `specs/<epic-key>/epic-context.md` where the ticket has a parent epic.
- The repository and the application documentation set, read-only.

## Sequence

1. Read `specs/<ticket-key>/change-intake.md`, written by the preceding step, and inherit R-G1 to R-G4 and R-C1 to R-C2 from `epic-context.md` where the parent epic is a `re-engineering` epic. Every inherited answer is offered as a default to confirm or narrow for this ticket.
2. **Problem.** Ask what is slow or poor, observed where and by whom.
3. **Measure.** Ask how it is measured: the metric, the tool, the environment and the workload. "It feels slow" is a hedge; an honest "we have no measure yet" is a gap and the first experiment is to create one.
4. **Baseline.** Ask for the measurement taken **now**, before any change, with the commit, environment and date. Evidence (timings, query plans, profiler output) may be attached. Mark it *engineer-reported*.
5. **Target.** A number, or "measurably better" with the margin that would count.
6. **Constraints.** Confirm that externally observable behaviour and contracts are preserved, and name any other constraint (for example no schema change, a deadline, a cost ceiling).
7. **Hot paths.** Ask which hot paths and load-sensitive areas are involved; `characterization-capture` gives them priority.
8. Play the frame back as confirmed paraphrase and write `specs/<ticket-key>/goal.md`.
9. Record via `jira-worklog` (`step=goal`, `outcome=complete`, or `blocked` where the measure or baseline is `open`).

## Outputs

- `specs/<ticket-key>/goal.md` — problem, measure, baseline, target, constraints, hot paths.
- A `step=goal` Jira comment.
