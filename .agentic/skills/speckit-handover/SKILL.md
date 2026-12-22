---
name: speckit-handover
description: Hand a completed task analysis to the Spec Kit specify stage as one action, gating on the analysis outcome so a blocked ticket never reaches a specification. Use immediately after task-analysis, or when resuming work on a ticket that already has a completed analysis.
workflow: feature-development
---

# Spec Kit Handover

Follow the shared conventions in `development-workflow-conventions.md`. This skill writes no repository file of its own beyond the pointer described below, and writes nothing to the ticket except through `jira-worklog`.

## Goal

Make the analysis and the specification one action rather than two.

Without this step an engineer is told where the analysis file is and asked to give it to the specify stage themselves. That is easily skipped, and the entire value of the analysis depends on it reaching Spec Kit — an analysis nobody fed into the specification is a document that cost an interview and changed nothing.

The skill also enforces the gate. A `blocked` analysis does not become a specification, because specifying against a ticket that is known to be underdefined produces a confident document built on the gap the analysis just found.

## The specify stage is a slash command, not a CLI subcommand

This determines the whole shape of the skill, so it is stated before the logic rather than buried in an edge case.

The pinned Spec Kit CLI (`specify`, v1.0.6) exposes `init`, `check`, `version`, `self`, `integration`, `extension`, and `preset`. **It has no specify subcommand.** The specify stage is a command surfaced inside the coding agent by `specify init`:

| Integration | Invocation |
|---|---|
| Most agents | `/speckit.specify` |
| Codex CLI, Command Code in skills mode | `$speckit-specify` |
| GitHub Copilot CLI | `/agents`, or address the agent directly in a prompt |

So this skill cannot shell out. It composes the invocation and issues it in the current agent session, which is the Section 8.3 fallback and the only correct form. Do not attempt to run `specify specify`; it does not exist and inventing it produces a confusing failure at the point the engineer is most invested.

This also means Spec Kit is not modified. The existing command is invoked with a file path, and Spec Kit remains independently usable.

## Inputs

- A ticket key, and the analysis at `specs/<ticket-key>/task-analysis.md`.
- That file's front matter, specifically `Status` and `Ticket`.
- The Spec Kit project state: a `.specify/` directory at the repository root, and the active integration.
- The normalised engineer identity from the `task-analysis` run, where the skill is invoked in the same session.

## Detection Logic

1. **Resolve the analysis.** Use the path from the `task-analysis` run where invoked in the same session. Otherwise resolve the ticket key as `task-analysis` does — explicit argument → git branch matching `[A-Z][A-Z0-9]+-\d+` → ask — and read `specs/<ticket-key>/task-analysis.md`. Where no analysis exists, say so and offer to run `task-analysis` first. Do not hand over an unanalysed ticket.

2. **Check Spec Kit is initialised.** Where no `.specify/` directory exists at the repository root, Spec Kit has not been initialised and the specify command will not be available in the agent. Say so and point at `specify init`. Do not run `init` unattended — it writes agent command files and asks for an integration, which is the engineer's choice.

3. **Read the terminal status** from the analysis front matter and branch on it. This is the gate and it is the substance of the skill.

| `Status` | Behaviour |
|---|---|
| `ready` | Proceed to step 4. |
| `ready (ungated)` | Warn that the gate could not be verified because the Atlassian MCP was unavailable, say what that means — the ticket was never checked for testable acceptance criteria — and require explicit engineer confirmation before proceeding. Silence is not confirmation. |
| `not ready — ADR pending review` | **Stop.** A significant architectural decision has not yet been accepted by a senior architect. Name the ADR and its status, and say that `adr` records the review outcome once it happens. There is no override, and there is no confirmation prompt — offering one here would make the architectural gate optional by the back door. |
| `not ready` | **Stop.** Do not compose or issue the specify invocation. Report the blocking items from the `## Open Items` and `## Unresolved Gaps` sections, and say what would close each. There is no override. |

4. **Resume check.** Where the analysis is already `ready` and was produced in an earlier session, offer to go straight to specify rather than re-running the analysis. Re-interviewing an engineer who has already answered is the fastest way to make the workflow resented.

5. **Compose the invocation.** Use the integration's form from the table above. The prompt names the analysis file as the authoritative statement of intent:

   `/speckit.specify Use specs/<ticket-key>/task-analysis.md as the authoritative statement of intent for this feature. It records the confirmed decisions, the approved clarifications, and the rejected alternatives from the pre-implementation analysis of <ticket-key>. Do not restate or re-derive the problem — build the specification on what that file already establishes, and where it is silent on something the specification needs, say so rather than inferring it.`

   Issue it in the current agent session. Where the integration cannot be determined, or the command is not available, emit the exact text for the engineer to paste and record that the fallback was used.

   Where the analysis links an `Accepted` ADR, append a sentence naming it: `The architectural decision for this feature is recorded in <adr path> and has been accepted; treat its chosen option and consequences as settled rather than reopening them.` A specification that re-litigates a decision an architect has already approved wastes the review that was just done.

6. **Reconcile the directories.** Where the specify stage creates its own feature directory, **leave the analysis file at its canonical path** and write a pointer to it from the feature directory. Do not copy it. Two copies of a decision record drift, and the moment they disagree neither can be trusted. The pointer is the only file this skill writes:

   ```text
   # Task Analysis

   The pre-implementation analysis for <ticket-key> is at
   `specs/<ticket-key>/task-analysis.md`. It is the authoritative record of the
   decisions behind this feature. This file is a pointer, not a copy.
   ```

7. **Record the handover** via `jira-worklog` with `step=speckit-handover`, the specify invocation used, the resulting feature directory, and whether the paste fallback was taken. Outcome is `pass` on a handover, `blocked` where the gate stopped it.

## Developer Questions

- Ungated analysis: *"This analysis finished without the Atlassian MCP, so it's marked `ready (ungated)` — the gate checks ran but I couldn't verify them against the ticket, and nothing was recorded on it. The specification will be built on an unverified gate. Do you want to go ahead anyway, or sign in and re-run the gate first?"*

- Blocked analysis, where the engineer asks to proceed regardless: *"I can't. The analysis ended `not ready` on `<items>`, and there's no override — that's deliberate rather than an oversight. Specifying against a ticket we already know is underdefined just moves the gap into the spec, where it's harder to see. What would close `<item>` is `<what is needed>`."*

- Pending ADR: *"This ticket has ADR `<number>` — `<title>` — at status `<status>`, and the architectural review hasn't been recorded yet. I can't start the specification until it's accepted. The review is a conversation with a senior architect; once you've had it, `adr` records the outcome and this unblocks. If you think the ADR isn't actually needed, that's a conversation to have with an architect rather than with me."*

- Resuming: *"There's a completed analysis for `<ticket-key>` from `<date>` and it came out ready. Do you want to go straight to the specification, or re-run the analysis first because something has changed?"*

- Spec Kit not initialised: *"Spec Kit isn't initialised in this repository, so the specify command won't be available in this session. You'll need to run `specify init` and pick an integration — that's your choice to make rather than mine. Shall I wait?"*

## Output Template

This skill writes at most one file, and only where the specify stage created a feature directory separate from the canonical analysis path.

```text
<feature-directory>/task-analysis.md

# Task Analysis

The pre-implementation analysis for <ticket-key> is at
`specs/<ticket-key>/task-analysis.md`. It is the authoritative record of the
decisions behind this feature. This file is a pointer, not a copy.
```

The handover comment on the ticket follows the `jira-worklog` template, with:

```text
Notes
Handed over to the Spec Kit specify stage.
Analysis: specs/<ticket-key>/task-analysis.md
Invocation: <the command issued, or "emitted for manual paste">
Feature directory: <path, or "none created">
```

## Acceptance Criteria

- A `not ready` analysis never results in a specify invocation, and no override exists.
- An analysis blocked on a pending ADR never results in a specify invocation, and is offered no confirmation prompt.
- A `ready (ungated)` analysis proceeds only after explicit engineer confirmation.
- A `ready` analysis produces a specify invocation naming the canonical analysis path.
- The analysis file is never copied into a feature directory; only a pointer is written.
- The analysis file itself is never modified by this skill.
- Spec Kit is not modified, and remains usable without this workflow.
- `specify init` is never run unattended.
- Every outcome, including a gate stop, produces a `step=speckit-handover` worklog comment.
- Invoked on a ticket with an existing `ready` analysis, the skill offers to skip straight to specify rather than re-interviewing.
- Where the slash command cannot be issued, the exact prompt text is emitted and the fallback is recorded.

## Edge Cases

| Case | Behaviour |
|---|---|
| No analysis file for the ticket | Offer to run `task-analysis` first. Never hand over an unanalysed ticket. |
| Analysis exists but has no `Status` in its front matter | Treat as untrusted. Do not guess the outcome from the body — re-run `task-analysis`. |
| `.specify/` absent | Report that Spec Kit is not initialised and point at `specify init`. Do not run it. |
| Integration cannot be determined | Emit the exact prompt text for the engineer to paste, and record that the fallback was used. |
| Specify creates no feature directory | Nothing to reconcile. Record the handover and stop. |
| A feature directory already holds a pointer from an earlier run | Overwrite the pointer. It is generated and carries no unique content. |
| Ticket changed materially since the analysis | The engineer decides. Offer a re-run; do not silently hand over an analysis of a ticket that no longer says the same thing. |
| Headless or CI invocation | Decline, as the rest of the workflow does. The handover depends on an analysis that required an interview. |
| Engineer asks the skill to start implementing after specify | Decline. Implementation is neither this skill's job nor this workflow's. |
| Handover succeeded | Continue with `speckit-progression` for clarify, plan, tasks, and analyze. |

## Frequency

Once per ticket, immediately after `task-analysis` reaches `ready`. Again only where the analysis is re-run after the ticket changes.
