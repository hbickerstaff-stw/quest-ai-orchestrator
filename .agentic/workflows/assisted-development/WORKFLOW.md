---
name: assisted-development
description: Entry point for all engineering work on a Jira ticket. Confirms the ticket, asks the engineer which kind of work it is — new feature, structural refactor or re-engineering — records the choice on the ticket, and hands off to the matching sub-workflow. Holds the prerequisites, epic context rule and configuration shared by all three.
skills:
  - jira-worklog
subworkflows:
  - feature-development
  - structural-refactor
  - re-engineering
---

# Assisted Development

## Purpose

Route each ticket to a workflow that starts from the right assumptions. "Development" covers activities with very different risks: new behaviour, moving code without changing behaviour, and changing internals for performance. One workflow with exceptions would become conditional logic guessing at intent; instead the engineer states the purpose of the change, and that selects the questions that matter.

| Sub-workflow | Purpose | Nature of change |
|---|---|---|
| `feature-development` | Add or change functionality | Behaviour changes; full analysis, Spec Kit, implementation review |
| `structural-refactor` | Engineering correctness and tidiness — moving code, namespaces, project boundaries | Never changes behaviour; lightweight, narrative-driven |
| `re-engineering` | Almost always performance | Changes internals deliberately; behaviour preserved; explore, then converge |

## Use When

- An engineer is about to start work on a ticket, of any kind.
- An engineer is about to open or update a pull request — continue in the sub-workflow already recorded on the ticket.

## Prerequisites

These apply to every sub-workflow.

**A configured Atlassian MCP server is required.** Every sub-workflow reads Jira and Confluence and writes Jira comments and labels through it. Without it there is no decision trail. See `atlassian-mcp-setup.md` for the endpoint, the authentication model, the verified client list, and the permissions used. Setup is a one-off step.

**The workflows cannot run unattended.** The SSO browser flow needs a human at a browser, and every sub-workflow is an interview with an engineer present. Do not design an automated or CI trigger against them.

**The application documentation set comes first.** These workflows build on the output of the `application-documentation` workflow and keep it current; they do not create it. Run that workflow on the repository before the first ticket.

**On Visual Studio Professional, do not delegate any step to a sub agent.**

**Run `epic-initiation` once per epic first.** Epic-scoped answers are recorded once in `specs/<epic-key>/epic-context.md` and inherited, whichever sub-workflow the epic's tickets use — most epics are feature work, some are re-engineering. `task-analysis` (feature), `goal-framing` (re-engineering) and `change-intake` (deployment ordering only) read the file. Where a ticket has a parent epic and the file is absent, stop and offer to run `epic-initiation`, or continue for this ticket alone and record that choice. Tickets with no parent epic, common for refactors, skip this.

**Definitions are read-only for the whole run, and every stage is gated on a hash check.** Before the routing step, before every numbered step of the chosen sub-workflow, and before any `jira-worklog` write, run:

```text
python .agentic/bin/verify-definitions.py --workflow <workflow-name> --stage <step-name>
```

`<workflow-name>` is `assisted-development` for the routing step and the chosen sub-workflow's name afterwards. A sub-workflow check also covers this file, because the shared configuration lives here. This is a deterministic script, not an agent judgement: it compares SHA-256 hashes against `.agentic/integrity-manifest.json`, and checks that manifest against the committed copy. Exit `0` means proceed. Any other exit code means stop immediately, show the engineer the script output verbatim, and do not continue, retry, or repair the files in place. See "Agent, skill and workflow definitions are immutable during a run" in `development-workflow-conventions.md`.

## Sequence

1. **Ticket.** Resolve the ticket key: explicit argument → current git branch name matching `[A-Z][A-Z0-9]+-\d+` → ask. Normalise the engineer identity once, per the conventions.
2. **Existing route.** If the ticket already has a `step=routing` comment, show it and ask whether to continue in that sub-workflow. Changing route on a ticket is not done here: a structural refactor that becomes re-engineering ends with `refactor-handover`, which creates a new linked ticket.
3. **Choose.** Show the three sub-workflows with the one-line purpose from the table above and ask which applies. Do not propose one from the Jira issue type, labels or text; the engineer chooses. Where the answer is unclear, ask what the change is for rather than choosing.
4. **Epic context.** Apply the epic context rule above.
5. **Record.** `jira-worklog` with `step=routing`, `outcome=pass`, and the chosen sub-workflow.
6. **Hand off.** Continue with step 1 of the chosen sub-workflow's `WORKFLOW.md`.

## Configuration

Shared by every sub-workflow and by `epic-initiation`. Sub-workflow files hold only their own values. Change a value here rather than in a skill body.

```yaml
workflow_version: 0.8.0

skills:
  jira-worklog: 0.4.0
  adr: 0.1.0
  documentation-update: 0.1.0
  change-summary: 0.1.0

jira:
  acceptance_criteria:
	custom_field_name: "Acceptance Criteria"
	description_headings: ["Acceptance Criteria", "Acceptance criteria", "AC"]
  requirements:
	description_headings: ["Requirements", "Scope", "What needs to be done"]

ticket_levels:
  implementation_level: [Task, Sub-task, Subtask]
  behaviour_level: [Story, User Story, Epic]
  default_for_unlisted: behaviour_level

labels:
  toolkit: agentic-toolkit
  per_skill_prefix: at-

interrogation:
  max_follow_ups: 2

output:
  pending_worklog_path: ".agentic-toolkit/pending-worklog.md"

adr:
  discovery:
	# Case-insensitive, searched at the application root then the repository root.
	docs_folder_candidates: [docs, doc, documentation, documents]
	adr_folder_candidates:
	  - adr
	  - adrs
	  - decisions
	  - architecture/decisions
	  - architecture-decisions
	default_docs_folder: docs
	default_adr_subfolder: adr
  numbering:
	digits: 4
	title_max_length: 60
  architects:
	# Reviewers permitted to accept an ADR, and the only people who may claim the
	# greenfield review exception. Names as they appear in Jira.
	senior_architects:
	  - Alan Stewart
	  - Matt Rochon
	  - Natallia Vehrina
	  - Maksym Shaiev
  review:
	formats: [meeting, call, async]
  significance:
	expected_per_application_per_quarter: 2   # advisory; never blocks
  exception:
	# Greenfield is per-repository state, not a central list. `agentic-init --greenfield`
	# writes the marker at setup; `agentic-init promote` removes it once the application
	# is live. The skill reads the marker and never accepts a verbal claim instead.
	marker_path: ".agentic-toolkit/greenfield.yaml"
  hot_path:
	services: [questions, sample-orchestration, postrep-ingest, postrep-dbm]
```

A repository may override the ADR values in `.agentic-toolkit/adr.yaml` — most usefully `adr_path`, to skip discovery entirely. Repository values win.

Bugs are not listed in `implementation_level`, so they fall to `behaviour_level` and any gap on one routes to product. Move them if that is wrong for your team.

## State Between Runs

- `.agentic-toolkit/pending-worklog.md` — written by `jira-worklog` when a Jira write fails, and drained by it on the next successful call. Shared by every sub-workflow and `epic-initiation`.
- The `step=routing` comment on the ticket — read on later runs to continue in the recorded sub-workflow.

## Conventions

See `development-workflow-conventions.md` for the rules every skill in every sub-workflow follows: the engineer is the arbiter, confirmed paraphrase, the distinction between a hedge and an honest gap, the outcome vocabulary, generated file front matter, the write scope, engineer identity, and the read-only constraint with its characterization-test exception.
