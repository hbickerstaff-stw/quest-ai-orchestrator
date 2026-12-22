---
name: refactor-handover
description: Run whenever a structural refactor turns out to need behavioural or performance change. Stops the structural work, records what was completed and what re-engineering is needed, creates a new Jira ticket linked to the original, and leaves the completed structural part reviewable on its own. The engineer may invoke it at any point; the workflow prompts for it when a deterministic trigger fires.
workflow: structural-refactor
---

# Refactor Handover

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions. Creating one linked Jira ticket is a deliberate extension of this skill's write scope, drawn narrowly: one ticket, one `relates to` link, no change to the original ticket's fields or status.

## Goal

Keep a structural refactor structural. When it stops being so, the remaining work moves to a ticket that will be run through `re-engineering`, so neither change hides inside the other.

## Triggers

The engineer may invoke this skill at any time. The workflow also prompts the engineer to consider it when any of these deterministic checks fires:

- a captured characterization test file's SHA-256 hash differs from `specs/<ticket-key>/characterization.md`, or a captured test fails;
- a public signature or contract changes in the change set;
- a migration changes or moves existing data.

A prompt is not a decision. The engineer may continue structurally; their reason is recorded verbatim.

## Sequence

1. State which trigger fired, or that the engineer invoked the skill.
2. Ask the engineer to describe:
	- what structural work is complete;
	- what re-engineering is needed and why.
	Play both back as confirmed paraphrase.
3. Draft the new ticket: summary, the handover record (completed work, captured tests with their hashes, the trigger, the re-engineering needed) and a reference to the original. Show the draft; the engineer confirms or amends it.
4. Create the ticket through the Atlassian MCP in the original ticket's project, and link it to the original with `relates to`. Discover tool names at runtime.
5. Record via `jira-worklog` on the original ticket (`step=handover`, `outcome=complete`) with the new ticket key, and on the new ticket with the handover record.
6. Tell the engineer to finish the completed structural part through `documentation-update`, `change-summary` and `refactor-review`, and to start the new ticket through `assisted-development`, choosing `re-engineering`. `goal-framing` will read the handover record.

## Outputs

- One new Jira ticket linked `relates to` the original.
- `step=handover` Jira comments on both tickets.
