---
name: change-intake
description: Run first on every ticket in the structural-refactor and re-engineering workflows. Captures, in a few short questions, the purpose of the change, the deployment stage of the code being touched, the broad areas affected and whether any migration is rollback-safe, so the later steps have a scope to work against without the full feature interrogation of task-analysis.
workflow: assisted-development
---

# Change Intake

Follow the shared conventions in `development-workflow-conventions.md`. The engineer is the arbiter, confirmed paraphrase, the hedge and honest-gap rules, the write scope, content safety and the read-only repository constraint are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

**Used by:** `structural-refactor` (step 1) and `re-engineering` (step 1). It is declared under `assisted-development` because it is shared; the calling sub-workflow is passed in and changes only the purpose question.

## Goal

Establish just enough scope for a non-feature change: what is being done and why, how far the touched code has travelled towards production, where the change lands, and whether its data changes can be undone. Feature development keeps its own intake inside `task-analysis` and does not use this skill.

Out of scope: acceptance criteria, design interrogation, hot-path and load-profile questions (those belong to `convergence` in re-engineering), file or dependency lists.

## Inputs

- A Jira ticket key and the calling workflow (`structural-refactor` or `re-engineering`), passed by the routing step.
- Through the Atlassian MCP: the ticket summary and description, using the field mapping in `workflows/assisted-development/WORKFLOW.md`. Discover tool names at runtime.
- `specs/<epic-key>/epic-context.md` where the ticket has a parent epic. Inherited answers are offered as defaults to confirm, never recorded unconfirmed: deployment ordering (E-C2 in a `feature` epic, R-C3 in a `re-engineering` epic) for step 2, and touched services (E-C3) or hot paths (R-C1) as a starting list for step 3.
- An existing `specs/<ticket-key>/change-intake.md` from a prior run.
- Where the ticket was created by `refactor-handover`, the handover record on the ticket, which pre-fills purpose and affected areas for confirmation.
- The repository and the application documentation set, read-only, to challenge answers.

## Sequence

0. **Re-run.** Where `change-intake.md` exists, play its answers back and ask which, if any, have changed. Only changed answers are re-asked; the file is rewritten, not appended to.
1. **Purpose.** Ask: *"In one or two sentences, what is being changed and why?"*
	- `structural-refactor`: also ask the engineer to confirm explicitly that no externally observable behaviour is meant to change. If they cannot, say the change may be re-engineering or feature work and offer to return to routing; their choice is recorded.
	- `re-engineering`: also confirm that externally observable behaviour and contracts are meant to stay the same. Measures and targets are left to `goal-framing`.
Ask explicitly; do not infer it. Where code spans stages, record the furthest. Code already in `production` raises the weight later steps give to rollback safety and characterization; it never adds questions here.
3. **Affected areas.** Ask for the broad areas — projects, services, modules, tables — not a file list. Challenge an area that the repository or documentation shows is wider than described, by naming what was observed.
4. **Rollback safety.** Ask only about migrations and data:
	- Does any migration change or move existing data?
	- Does any change touch the migrations history (squash, rename, reorder, delete)?
	Where either is yes, ask how the change is rolled back. "Restore from backup" is a hedge unless a tested restore path is named.
5. Play the four answers back as one confirmed paraphrase.
6. Write `specs/<ticket-key>/change-intake.md` with the generated-file front matter and the four sections.
7. Record via `jira-worklog` (`step=intake`, `outcome=complete`, or `blocked` where an answer remains `open` after the follow-up limit).

## Outputs

- `specs/<ticket-key>/change-intake.md` — purpose, deployment stage, affected areas, rollback safety. Read by `characterization-capture` (affected areas), `structural-narrative` (which appends to it), `goal-framing` and the review skills.
- A `step=intake` Jira comment.

## Output Template

```text
Generated: <date>
Skill: change-intake
Skill-Version: <version>
Ticket: <ticket-key>
Workflow: <structural-refactor | re-engineering>
Engineer: <engineer identity>
Status: <ready | not ready>

# Change Intake — <ticket-key>

## Purpose
<confirmed paraphrase>
Behaviour preserved: <confirmed | not confirmed — rerouted to <workflow>>

## Deployment Stage
<local | shared-dev | integrated-test | staging | production>

## Affected Areas
- <area> — <one line>

## Rollback Safety
Data changed or moved by a migration: <yes | no>
Migrations history touched: <yes | no>
Rollback: <how, or "not applicable">
```

## Edge Cases

| Situation | Behaviour |
|---|---|
| The engineer cannot confirm behaviour is preserved | Offer to return to routing. If they continue, record the answer verbatim; the review skills will treat any behaviour change as a finding. |
| The ticket has no description | Proceed; the four answers become the description of record on the ticket's worklog comment. |
| A handover record exists | Pre-fill purpose and affected areas from it and ask for confirmation, not fresh answers. |
