---
name: speckit-progression
description: Carry a ticket through the Spec Kit stages that follow specify — clarify, plan, tasks, and analyze — one stage at a time, recording each completed stage on the Jira ticket. Use immediately after speckit-handover, or when resuming a ticket whose feature directory already holds some Spec Kit artifacts.
workflow: feature-development
---

# Spec Kit Progression

and writes nothing to the ticket except through `jira-worklog`. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Turn a handed-over analysis into a reviewed specification, plan, and task breakdown, with the ticket carrying one comment per completed stage.

A Jira task in this workflow is complex enough that it needs a further breakdown before implementation. `task-analysis` decides *what* and *why*, and `speckit-handover` gets that into a specification. This skill takes the specification the rest of the way to an ordered, testable task list, and makes sure every stage leaves a trace on the ticket so the reasoning behind the breakdown survives as well as the reasoning behind the design.

## The stages are slash commands, not CLI subcommands

As with specify, the pinned Spec Kit CLI (v1.0.6) has no subcommand for any of these stages. Each is a command surfaced inside the agent by `specify init`, and this skill issues it in the current session.

| Stage | Most agents | Codex CLI, Command Code in skills mode |
|---|---|---|
| clarify | `/speckit.clarify` | `$speckit-clarify` |
| plan | `/speckit.plan` | `$speckit-plan` |
| tasks | `/speckit.tasks` | `$speckit-tasks` |
| analyze | `/speckit.analyze` | `$speckit-analyze` |

Where the integration cannot be determined or a command is not available, emit the exact text for the engineer to paste and record that the fallback was used, as `speckit-handover` does.

## Inputs

- A ticket key, and the analysis at `specs/<ticket-key>/task-analysis.md`.
- The feature directory created by the specify stage, from the `speckit-handover` run or from the pointer file `<feature-directory>/task-analysis.md`.
- The Spec Kit artifacts in that directory: `spec.md`, `plan.md`, `tasks.md`.
- The normalised engineer identity and mode from the `task-analysis` run, where invoked in the same session.

## Detection Logic

1. **Resolve the ticket and feature directory.** Use the values from the `speckit-handover` run where invoked in the same session. Otherwise resolve the ticket key as `task-analysis` does, and find the feature directory by the pointer file naming `specs/<ticket-key>/task-analysis.md`. Where no handover has happened, say so and offer to run `speckit-handover`. Never run a later stage against a ticket that was not handed over, because that bypasses the analysis gate.

2. **Determine the resume point** from the artifacts present, and offer it rather than restarting:

   | Present | Next stage |
   |---|---|
   | `spec.md` only | clarify |
   | `spec.md`, clarifications recorded in it | plan |
   | `plan.md` | schema approval, where the plan adds a table without a `speckit:schema-approval` comment; otherwise tasks |
   | `tasks.md` | analyze |

3. **Run the stages in order**, one at a time. Before each stage, say which stage is next and what it will produce. After each stage, summarise the result to the engineer and ask them to confirm it before moving on. The engineer is the arbiter here as everywhere else in the workflow; an unreviewed stage output is not a completed stage.

   - **clarify.** Seed the invocation with the analysis: `<clarify command> The confirmed decisions and approved clarifications for this feature are in specs/<ticket-key>/task-analysis.md. Do not re-ask anything that file already answers; ask only about what the specification needs and the analysis is silent on.` Questions clarify raises are answered by the engineer, never by the agent, under the same hedge and honest-gap rules as the interrogation.
   - **plan.** Where the analysis links an `Accepted` ADR, name it in the invocation and say its chosen option is settled. A plan that contradicts an accepted ADR is reported to the engineer as a conflict, not silently accepted.
   - **schema approval.** Runs after plan and before tasks, whenever the plan or its `data-model.md` introduces a new database table. For each new table, present its design — name, columns with types and nullability, primary key, foreign keys, indexes — alongside any design approved in the analysis's `Approved Schema` section, highlighting differences. The engineer must explicitly approve each table's design. Only an unambiguous approval statement counts; "looks fine", "go ahead", silence, or "whatever you think" is challenged as a hedge, and the agent never approves on the engineer's behalf. Where the engineer wants changes, re-run plan with them and present again. Record via `jira-worklog` with `step=speckit:schema-approval`, one decision per table naming the engineer as approver and summarising the design. Where no new table is introduced, record nothing and move on. **tasks does not run while any new table is unapproved**; after two follow-ups without approval, the run ends `blocked` with the unapproved tables as open items. `implementation-review` later checks migrations against these approvals.
   - **tasks.** Check the output against the `task-decomposition` principles: each task small enough to produce an inspectable output, ordered so blocking uncertainty resolves first, with an acceptance check traceable to the specification. Report any task that fails those checks and let the engineer decide whether to regenerate.
   - **analyze.** Report every finding. A `CRITICAL` finding, or any finding the engineer does not accept, leaves the run `blocked`.

4. **Record each stage** via `jira-worklog` immediately after the engineer confirms it, with `skill=speckit-progression` and `step=speckit:<stage>`. Do not batch stages into one comment and do not defer to the end — a run abandoned after plan must still show clarify and plan on the ticket.

   | Stage result | `outcome` |
   |---|---|
   | Stage completed and confirmed | `pass` |
   | clarify answered questions and recorded them in the spec | `resolved` |
   | clarify found nothing to ask | `skipped`, with the reason |
   | Engineer could not answer a clarify question | `gaps-found`, with the question as an open item |

5. **Record the terminal state** as a final `step=speckit:summary` call: `complete` where analyze passed and the engineer accepted the task list, `blocked` otherwise, naming the blocking findings or open items.

6. **Stop before implement.** Implementation is not this workflow's job. Tell the engineer the task list is ready, that `/speckit.implement` is theirs to run, and that `implementation-review` should be run once implementation is done and before the pull request.

## Developer Questions

- After each stage: *"`<stage>` is done — `<one-line summary>`. Does that match what you intend? If it does I'll record it on `<ticket-key>` and move on to `<next stage>`."*
- Plan conflicts with an accepted ADR: *"The plan chooses `<X>`, but ADR `<number>` accepted `<Y>`. Either the plan is wrong or the decision needs revisiting with an architect. Which is it?"*
- Schema approval: *"The plan adds the table `<table>`: `<columns with types and nullability>`, primary key `<pk>`, foreign keys `<fks>`, indexes `<indexes>`. `<Differences from the analysis's approved design, or: The analysis has no approved design for it.>` Tables are hard to change once data is in them, so I need your explicit approval before the task list is generated. Do you approve this schema as it stands, or what would you change?"*- A task fails the decomposition checks: *"Task `<id>` — `<title>` — `<why it fails>`. Do you want me to regenerate the task list, or is it acceptable as written?"*
- Resuming: *"`<feature-directory>` already has `<artifacts>`. Shall I pick up at `<stage>`?"*

## Output Template

Each stage comment follows the `jira-worklog` template, with:

```text
Notes
Spec Kit stage: <stage>
Feature directory: <path>
Artifact: <path of the file the stage wrote or updated>
Invocation: <the command issued, or "emitted for manual paste">
```

Decisions confirmed during clarify go in `Decisions`, and unanswered clarify questions in `Open items`. For tasks, `Notes` also carries the task count and the number of parallelisable tasks. For analyze, it carries the finding count by severity.

## Acceptance Criteria

- No stage runs for a ticket that was not handed over by `speckit-handover`.
- Stages run in the order clarify, plan, schema approval (where a table is added), tasks, analyze, and each waits for engineer confirmation.
- Every completed stage produces exactly one `step=speckit:<stage>` worklog comment, written before the next stage starts.
- The run ends with one `step=speckit:summary` comment carrying `complete` or `blocked`.
- clarify never re-asks a question the analysis already answers, and the agent never answers one on the engineer's behalf.
- `/speckit.implement` is never issued by this skill.
- Where the plan adds a database table, tasks never runs until the engineer has explicitly approved each new table's design, and each approval is recorded as a `step=speckit:schema-approval` comment naming the engineer.
- No Spec Kit artifact is copied into `specs/<ticket-key>/`, and the analysis file is never modified.

## Edge Cases

| Case | Behaviour |
|---|---|
| Engineer stops midway | Nothing further is needed; the completed stages are already on the ticket. The next run resumes from the artifacts. |
| Engineer re-runs a stage | Run it and record a new comment. Never edit the earlier one. |
| clarify changes something the analysis confirmed | Stop and report the conflict. The analysis is authoritative; changing a confirmed decision means re-running `task-analysis`. |
| analyze reports a `CRITICAL` finding | Record `blocked` with the finding as an open item. Offer to re-run the affected stage. |
| Optional `/speckit.checklist` requested | Run it and record it as `step=speckit:checklist`. It is not part of the default sequence. |
| Visual Studio Professional host | Every stage and every worklog call runs in the main context. See `visual-studio-limitations.md`. |
| Headless or CI invocation | Decline, as the rest of the workflow does. |

## Frequency

Once per ticket, immediately after `speckit-handover`. Again, per stage, only when a stage is re-run.
