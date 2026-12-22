---
name: epic-initiation
description: Establish the aims and shared context of a Jira epic once, before its first task is worked, review whether the Jira breakdown delivers those aims, and record the epic-scoped answers so every task analysed through assisted-development inherits them rather than re-asking them.
skills:
  - jira-worklog
  - epic-analysis
  - epic-reengineering-analysis
---

# Epic Initiation

## Purpose

Capture once what every ticket in an epic shares, and check the epic's breakdown before delivery starts rather than part way through it.

Running `assisted-development` on each task asked the same epic-level questions every time — whether the work is on the respondent completion path, and what must be deployed in what order — and the answers rarely changed between tasks. That cost engineers time without improving the analysis. This workflow asks them once, for the whole epic, and `task-analysis` inherits them.

It also looks at the epic as a whole, which a task-level analysis cannot: whether the child tickets actually deliver the epic's aims, whether anything is missing, overlapping or mis-sized, and whether the enabling work implied by the deployment ordering has a ticket. Gaps and refinements are proposed to the engineer, who takes them to the people who own the breakdown.

## Use When

- An engineer is about to start the first task in an epic.
- The epic's breakdown has changed materially and the shared context may no longer hold.
- An engineer wants to review whether an epic's tickets deliver its aims.

## Prerequisites

The same as `assisted-development`: a configured Atlassian MCP server (see `atlassian-mcp-setup.md`), an engineer present, and the application documentation set already produced by the `application-documentation` workflow. The workflow cannot run unattended.

**On Visual Studio Professional, do not delegate any step to a sub agent.**

**Definitions are read-only for the whole run, and every stage is gated on a hash check.** Before starting each numbered step in the sequence below, and before any `jira-worklog` write, run:

```text
python .agentic/bin/verify-definitions.py --workflow epic-initiation --stage <step-name>
```

Exit `0` means proceed. Any other exit code means stop immediately, show the engineer the script output verbatim, and do not continue, retry, or repair the files in place. See "Agent, skill and workflow definitions are immutable during a run" in `development-workflow-conventions.md`.

## Sequence

1. `jira-worklog` — **A dependency, not a sequential step.** Invoked by the epic analysis after every completed phase, writing to the epic.
2. **Epic type.** Ask the engineer whether the epic is `feature` work (the default) or `re-engineering` — changing how existing behaviour works internally, typically for performance, without changing what users observe. Do not infer it from Jira metadata. On a re-run, read `Epic-Type` from the existing context file and confirm it. Record via `jira-worklog` (`step=epic-type`).
3. Run exactly one analysis:
	- `feature` → `epic-analysis` — preflight, epic gate, aims and shared context, breakdown review, routing, and the epic context file.
	- `re-engineering` → `epic-reengineering-analysis` — the same phases, framed around the problem, measure, baseline, target and preserved behaviour.

An epic with both kinds of work is analysed by its dominant type; tickets of the other type are flagged in the breakdown review and run through their own sub-workflow.

After this workflow, each task in the epic enters through `assisted-development` and is routed to its sub-workflow; each sub-workflow reads the epic context file.

## Outputs

```text
specs/<epic-key>/epic-context.md   the epic's aims, shared context, coverage and refinements
```

And Jira comments and labels on the epic, written by `jira-worklog`. No child ticket is modified.

## State Between Runs

- `specs/<epic-key>/epic-context.md` — written by the epic analysis with its `Epic-Type`, and read by it on a re-run, by `task-analysis` in feature work and by `goal-framing` and `change-intake` in re-engineering.
- `.agentic-toolkit/pending-worklog.md` — shared with `assisted-development`, written and drained by `jira-worklog`.

## Configuration

This workflow shares the configuration in `workflows/assisted-development/WORKFLOW.md` — Jira field mappings, ticket levels, labels, follow-up limits and output paths — so the two cannot drift. Only the values below are its own.

```yaml
workflow_version: 0.1.0

skills:
  jira-worklog: 0.4.0
  epic-analysis: 0.1.0
  epic-reengineering-analysis: 0.1.0

output:
  epic_context_path: "specs/<epic_key>/epic-context.md"
```

## Conventions

See `development-workflow-conventions.md`. Every rule there applies unchanged: the engineer is the arbiter, confirmed paraphrase, hedge versus honest gap, outcome vocabulary, write scope, engineer identity, and the read-only constraint.

## Deferred

- Applying approved breakdown refinements in Jira. The write scope convention forbids editing tickets; a human applies them.
- Automatic re-runs when the epic's breakdown changes. The engineer decides when the shared context needs revisiting.
