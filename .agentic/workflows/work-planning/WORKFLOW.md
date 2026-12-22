---
name: work-planning
description: Help a lead developer evaluate a body of work before it becomes Jira epics — reading Confluence specs, mapping them against the existing application, and interrogating the lead to break the work into candidate epics with a dependency order. Iterative by design; each run refines a local plan file rather than starting again.
skills:
  - planning-analysis
---

# Work Planning

## Purpose

Turn specifications into an ordered, understood breakdown before any epic exists.

`epic-initiation` assumes an epic has already been carved out and `assisted-development` assumes a ticket. Before both, a lead developer reads a set of Confluence pages, compares them against what the application already does, works out what is new, what is risky and what must come first, and shapes that into epics. This workflow supports that work with the same interrogation approach as `assisted-development`: the agent reads, observes and challenges; the lead decides.

Nothing is regenerated from scratch, and nothing decided earlier is silently lost.

Once the lead confirms an epic's breakdown, the workflow finishes by creating that epic and its agreed tasks in Jira as detailed tickets — purpose, scope, current state, quoted specification, acceptance criteria drawn from the Confluence specs and confirmed by the lead, dependencies, risks, open questions and sources — linked by their dependencies, so the plan and the tickets start out identical and each ticket can be picked up without reading the plan.

## Use When

- A lead developer is evaluating a new initiative, feature set or body of specs before it is broken into epics.
- Specs, constraints or understanding have changed and an existing plan needs refining.
- A spike, prototype or conversation has produced information that changes the breakdown or the order.

It is not needed for every piece of work. A change that is already one epic starts at `epic-initiation`.

## Model Requirements

Run this workflow on Claude Opus 5.5 or a more capable model. This is a requirement, not a preference. Where that model is not available, do not start the run.

Planning holds a whole initiative in view at once: several Confluence pages, the documentation set, the repository, and every scope item, epic, dependency, risk and open question across iterations. Decomposition and sequencing require reasoning about coverage, standalone value, critical paths and conflicting specs together, and ticket detail requires drafting acceptance criteria that are faithful to the cited spec without overstating it. Smaller or faster models lose that thread quietly: the plan reads well, but epics overlap, dependencies are missed, and criteria drift from the source. Tickets created in Jira from such a plan carry those errors into every later workflow.

The model choice is made by the lead when starting the session; the workflow cannot select or verify it.

## Prerequisites

- **A configured Atlassian MCP server**, used to read Confluence pages and existing Jira epics, and to create the confirmed epics and tasks. The lead needs permission to create issues in the target project. See `atlassian-mcp-setup.md`.
- **A lead developer present.** The workflow is an interview and cannot run unattended.
- **The application documentation set**, produced by `application-documentation`, as the source of truth for what already exists.

**On Visual Studio Professional, do not delegate any step to a sub agent.**

**Definitions are read-only for the whole run, and every stage is gated on a hash check.** Before starting each numbered step in the sequence below, and before any Jira write, run:

```text
python .agentic/bin/verify-definitions.py --workflow work-planning --stage <step-name>
```

Exit `0` means proceed. Any other exit code means stop immediately, show the lead the script output verbatim, and do not continue, retry, or repair the files in place. See "Agent, skill and workflow definitions are immutable during a run" in `development-workflow-conventions.md`.

## Sequence

1. **Initiative.** Resolve the initiative slug: explicit argument → ask. Where `specs/plans/<slug>/plan.md` exists this is an iteration, not a new plan; say which iteration it will be.
2. **Plan.** Run `planning-analysis`. On a first run it moves through every phase; on an iteration it starts with the change review and revisits only the phases the changes affect.
3. **Ticket detail.** For each candidate epic the lead confirms as ready, `planning-analysis` re-reads the cited Confluence pages and drafts the full epic and task descriptions from them: context, quoted specification, description, and acceptance criteria that cite their source page and section. The lead reviews each task's draft criteria. Nothing is inferred where the spec is silent; such gaps are listed on the ticket.
4. **Create.** `planning-analysis` creates the tickets one at a time. Immediately before each ticket is created, the lead reviews it and explicitly agrees its acceptance criteria; a ticket whose criteria are not agreed is not created. The skill then links tickets by their recorded dependencies and records the keys, links and agreements in the plan. Epics not yet ready stay in the plan for a later iteration.
5. **Close the iteration.** The skill writes the plan and appends an iteration entry. The lead chooses whether the plan needs another iteration.

Each created epic then goes through `epic-initiation`, and each task through `assisted-development`. After an epic is created, changes to its breakdown are made through `epic-initiation`, not here.

## Outputs

```text
specs/plans/<slug>/plan.md         the current plan: scope, current state, epics, order, risks, open questions
specs/plans/<slug>/iterations.md   append-only log of each iteration: what changed, why, and what was decided
```

Both are local files the lead commits. The planning history lives in `iterations.md`, because no ticket exists during planning to hold a worklog.

Nothing else is written to Jira, and nothing is written to Confluence. See the `work-planning` exception under "Write scope" in `development-workflow-conventions.md`.

## State Between Runs

- `plan.md` — rewritten each iteration to reflect the current position. Item identifiers are stable across iterations.
- `iterations.md` — appended each iteration, never rewritten. It is the decision trail.
- The Confluence page versions read last time, recorded in `plan.md`, so the next iteration can report which pages changed.
- The Jira keys of created epics and tasks, and the links between them, recorded in `plan.md`. Before creating anything, the skill checks these keys; a recorded key or link is never created again.
- Drafted ticket descriptions, recorded in `plan.md`, so a declined confirmation does not lose them.

## Configuration

Values shared with the other development workflows — follow-up limits, ticket levels, the senior architect list — are read from `workflows/assisted-development/WORKFLOW.md`, so they cannot drift. Only the values below are this workflow's own.

```yaml
workflow_version: 0.2.0

skills:
  planning-analysis: 0.2.0

output:
  plan_path: "specs/plans/<slug>/plan.md"
  iterations_path: "specs/plans/<slug>/iterations.md"

planning:
  # Advisory only; a larger plan is flagged for the lead, never blocked.
  max_candidate_epics_before_flag: 8

jira_creation:
  epic_issue_type: Epic
  task_issue_type: Task
  # Added alongside labels.toolkit from assisted-development.
  label: at-work-planning
  # Link created issues by their recorded dependencies.
  link_dependencies: true
  dependency_link_type: Blocks
  # Asked once per initiative and recorded in plan.md; never inferred.
  project_key: ask
```
