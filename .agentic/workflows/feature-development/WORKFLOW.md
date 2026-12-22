---
name: feature-development
parent: assisted-development
description: The assisted-development route for new feature work. Gate whether a Jira ticket is well enough defined to start work, interrogate the engineer until the design has no unresolved ambiguity, and record every decision on the ticket so the reasoning behind a change survives the change.
skills:
  - jira-worklog
  - task-analysis
  - adr
  - speckit-handover
  - speckit-progression
  - task-decomposition
  - documentation-update
  - change-summary
  - implementation-review
  - characterization-capture
csharp_agents:
  - dotnet-expert
csharp_skills:
  - csharp-expert
  - dotnet-library
  - dotnet-nuget-ef-testing
  - dotnet-package-vulnerability-audit
---

# Feature Development

A sub-workflow of `assisted-development`. Entered through that workflow's routing step when the engineer chooses new feature work. The prerequisites, epic context rule, shared configuration and hash gate in `workflows/assisted-development/WORKFLOW.md` apply here and are not restated.

## Purpose

Make pre-implementation analysis consistent and evidenced, with the engineer as the arbiter of every decision and a trail on the ticket.

Two failures are being addressed. The first is work starting on a ticket nobody can test, where the acceptance criteria describe an aspiration rather than an observable result. The second is a design decision that exists only in the head of the engineer who made it, so that six months later nobody can say why the pipeline was built rather than the existing endpoint reused. The gate addresses the first; the interrogation and the worklog address the second.

The agent never answers a question on the engineer's behalf. It reads the ticket and the codebase in order to *challenge* an answer — "there is an existing endpoint at `X` that appears to serve this data; why is a new pipeline needed?" — and then records what the engineer decides. An analysis the agent filled in proves nothing.

## Use When

- An engineer is about to start work on a ticket.
- An engineer is about to begin the Spec Kit specify stage.
- A ticket's readiness to start is disputed.
- A prior analysis left unresolved items that are now ready to close.
- An engineer has finished implementing a ticket and is about to open or update a pull request — run `implementation-review`.

Do not run it to answer a narrow question about a ticket. It is an interview and it takes an engineer's attention.

## Prerequisites

The prerequisites in `workflows/assisted-development/WORKFLOW.md` — the Atlassian MCP, an attended run, the application documentation set, epic initiation, no sub agents on Visual Studio Professional, and the definition hash gate — apply in full. In this workflow `task-analysis` reads the set to challenge answers, `documentation-update` maintains it after every change, and `implementation-review` checks it was maintained.

The hash gate runs with this workflow's name:

```text
python .agentic/bin/verify-definitions.py --workflow feature-development --stage <step-name>
```

It checks this workflow, every skill it declares, the parent `assisted-development` definition, and the shared docs.

## C# Projects

A repository is a C# project when it contains a `*.csproj` or `*.sln` file. `agentic-init` detects this and installs the `csharp_agents` and `csharp_skills` listed in the front matter; the integrity manifest then protects them as part of this workflow. Where none are installed, skip this section.

In a C# project, `dotnet-expert` is the authority for layering, dependency direction, error handling, dependency injection, class shape, and project conventions, with `D:\dotnet\sample-orchestration` as the exemplar. It relies on `csharp-expert` for every line of C#, `dotnet-library` for AutoMapper, Hangfire and FusionCache, `dotnet-nuget-ef-testing` for projects, packages, EF Core and tests, and `dotnet-package-vulnerability-audit` for any package added or updated.

Apply them at these points:

- `task-analysis` — use the `dotnet-expert` rules to challenge proposed designs, for example a repository referencing `Domains`, a new factory replacing standard DI, or an error path that does not use the `ServiceCore*` exceptions and error catalogue.
- `speckit-progression` — check the plan and task list against the same rules and the exemplar's project and folder layout before tasks runs.
- *Implementation* — the engineer's agent follows `dotnet-expert` and its skills.
- `implementation-review` — run check C13 (.NET conventions).

**On Visual Studio Professional, do not delegate to `dotnet-expert` as a sub agent.** Read `.agentic/agents/dotnet-expert.md` and the skills above and apply them directly in the current session.

## Modes

**Full.** Every interrogation domain that applies. The default, and the mode for any engineer not explicitly on the reduced track.

**Light.** The problem and corner-case domains always run; the performance, system-design, and cross-application domains run only where the change touches their subject. The agent proposes which apply with a one-line reason each and the engineer confirms or overrides. Light mode reduces breadth, never rigour — the follow-up limits, paraphrase confirmation, and open-item handling are identical.

**Re-run.** Invoked on a ticket that already has an analysis file. Phase 1 is re-run in full, because a ticket may have changed since, but confirmed answers from the interrogation are carried forward rather than re-asked. The prior file is superseded, not appended to.

## Sequence

1. `jira-worklog` — **A dependency, not a sequential step.** It is invoked by `task-analysis` after every completed phase and will be invoked by later skills in this workflow the same way. Do not expect it to run once at the start.
2. `task-analysis` — Preflight, input gate, gap routing, interrogation, and the analysis file. The workflow's substance.
3. `adr` — **Conditional.** Runs only where the analysis meets the significance test in `significance-criteria.md`, which most tickets do not. Writes the decision record and gates on senior-architect review. Where it runs, it blocks step 4 until the ADR is accepted.
4. `speckit-handover` — Gates on the analysis outcome and hands a ready analysis to the Spec Kit specify stage. Consumes the analysis file; runs only after `task-analysis` reaches a terminal state and any required ADR is accepted.
5. `speckit-progression` — Carries the specification through clarify, plan, tasks, and analyze, one stage at a time with engineer confirmation, recording a Jira comment per stage. Where the plan adds a database table, the engineer must explicitly approve each new table's design before tasks runs. Checks the generated task list against `task-decomposition`. Stops before implement.
6. *Implementation* — the engineer's own work, for example `/speckit.implement`. Not driven by this workflow.
7. `documentation-update` — After implementation. Updates the application documentation set for the change — functional areas, database definitions including every approved new table, integrations, patterns, testing, performance and security — so it remains the single source of truth. Never edits hand-written documentation.
8. `change-summary` — Writes a concise, human-oriented ticket summary and re-condenses the parent epic's summary, so readers start at the epic summary, drill into ticket summaries, and open Spec Kit artifacts only when essential.
9. `implementation-review`
10. `characterization-capture` in `gap-check` mode — After the review. Captures the finished change's behaviour as tagged characterization tests and maps each to an acceptance criterion; behaviour with no matching criterion is a *for information* finding the engineer classifies as incidental or as a missing criterion to raise with product.

each Spec Kit stage, any schema approval, the documentation update, and each review finding.

## Outputs

```text
specs/<ticket-key>/task-analysis.md     the analysis, written by task-analysis
specs/<ticket-key>/implementation-review.md   the review, written by implementation-review
specs/<ticket-key>/characterization.md   captured tests, hashes and criterion mapping, written by characterization-capture
<feature-directory>/task-analysis.md    a pointer to the above, written by speckit-handover
<feature-directory>/spec.md, plan.md, tasks.md   written by Spec Kit, driven by speckit-progression
<docs>/adr/NNNN-<title>.md              a decision record, written by adr
<docs>/adr/README.md                    written once by adr, at first-time setup
<docs>/changes/<epic-key>/<ticket-key>.md   the ticket summary, written by change-summary
<docs>/changes/<epic-key>/README.md     the epic summary, re-condensed by change-summary
.agentic-toolkit/pending-worklog.md     failed Jira writes awaiting retry, written by jira-worklog
```

Jira itself carries one comment per completed step, plus the `agentic-toolkit` and `at-<skill>` labels, and `at-review-attention` where a review left anything unresolved.

## State Between Runs

- `specs/<ticket-key>/task-analysis.md` — written by `task-analysis`, and read by it on a re-run to carry confirmed answers and open items forward.
- `.agentic-toolkit/pending-worklog.md` — written by `jira-worklog` when a Jira write fails, and drained by it on the next successful call.
- `<docs>/adr/` — written by `adr` and read by it on every later run, for numbering, related decisions, and the per-quarter frequency signal. It is the one place this workflow's state is intended to be committed and shared rather than kept local.

## Configuration

Feature-only defaults. Shared values — Jira field mappings, ticket levels, labels, `interrogation.max_follow_ups`, the pending worklog path and the `adr` block including `hot_path` — live in `workflows/assisted-development/WORKFLOW.md` and are not repeated here. Change a value where it is defined, not in a skill body.

```yaml
workflow_version: 0.8.0

skills:
  task-analysis: 0.4.0
  speckit-progression: 0.2.0
  implementation-review: 0.2.0

interrogation:
  default_mode: full
  always_run_domains: [D1, D2]
  conditional_domains:
	D5:
	  condition: contract-change-identified-in-D4.3

output:
  analysis_path: "specs/<ticket_key>/task-analysis.md"
  review_path: "specs/<ticket_key>/implementation-review.md"
```

## Conventions

See `development-workflow-conventions.md` for the rules every skill in this workflow follows: the engineer is the arbiter, confirmed paraphrase, the distinction between a hedge and an honest gap, the outcome vocabulary, generated file front matter, the write scope, engineer identity, and the read-only constraint.

## Architectural Gate

Most tickets never reach this. The significance test in `significance-criteria.md` is shared by `task-analysis` and `adr` so the two cannot disagree, and it is deliberately reluctant: a category match **and** a failed reversal test, with an expected rate of one or two ADRs per application per quarter. Borderline defaults to no ADR.

Where it does match, `adr` is a gate rather than a report. The decision record is reviewed by a senior architect **before** implementation, which is the entire point — an ADR written afterwards documents what was already built and reviews nothing. So a required ADR leaves the ticket not ready, and `speckit-handover` refuses to specify against it.

Two escape routes exist, both owned by `adr` and both leaving a named person in the record: an architect judging that no ADR is needed, and the review exception for a senior architect working on an application not yet in production. Neither is offered as a default, and the exception is recorded visibly on the ADR and in the worklog so exceptions can be counted.

Greenfield status is repository state rather than a list someone maintains centrally. `agentic-init --greenfield` writes the marker at setup, and `agentic-init promote` removes it when the application goes live. A central list decays silently — it is edited in one place and read in another, and nobody notices when an application outgrows it. A marker sitting in the repository is visible in review, is committed with the code, and turns promotion into a deliberate act rather than an omission. The skill will not accept a verbal claim in its place, because a claim that cannot be checked is not a condition.

This skill is also the one place in the workflow that writes repository files beyond its own analysis output. That is an explicit amendment to the write scope convention, not an oversight — an ADR belongs beside the code it governs. It stays inside the ADR folder, and the engineer commits it.

## Schema Approval

A new database table is never accepted by default. Tables are long-lived, shared, and expensive to change once data is in them, so the engineer must explicitly approve each new table's design, and that approval is on the ticket.

It is checked at three points, so that approval happens before building and is verified after it:

1. `task-analysis` D3.5 asks whether the change adds tables and, where it does, plays the design back for explicit approval, writing it under `Approved Schema` in the analysis file. A design not yet settled is an open item, not a failure.
2. `speckit-progression` presents every table the plan or `data-model.md` introduces, with differences from the analysis highlighted, and does not run tasks until each is explicitly approved (`step=speckit:schema-approval`).
3. `implementation-review` check C6 (rule R-D6) compares every table created by a migration with its recorded approval, and asks for explicit approval of any that is unapproved or has drifted.

Only an unambiguous statement of approval counts. "Looks fine", "go ahead" and silence are challenged as hedges, and the agent never approves on the engineer's behalf.

## Implementation Review

`implementation-review` keeps its own `config.yaml` and `references/` beside its `SKILL.md` — thresholds, path patterns, and `architecture-rules.md`. A repository may override the config in `.agentic-toolkit/review.yaml`. The rules are drafts: circulate `architecture-rules.md` to the leads and architects for review before the pilot.

## Documentation as the Source of Truth

The application documentation set is the single, tool-agnostic record of what the application is and does. Spec Kit artifacts describe one feature at one moment and belong to one tool; they are working material for implementation, not the record. Where they overlap, the documentation set wins.

That is a deliberate duplication. It keeps the workflow free to replace Spec Kit without losing the application's description, and means an engineer or agent arriving at the repository reads one place. Accordingly, `documentation-update` sources every statement from the code, `task-analysis.md`, or a confirmed engineer answer — never from a Spec Kit artifact alone — and follows `documentation-workflow-conventions.md` so its output is indistinguishable in form from the documentation workflow's own.

Structural changes — a new functional area, project, or database connection — are escalated to the owning documentation skill as an incremental run rather than patched in.

## Spec Kit Handover

`speckit-handover` hands a completed analysis to the Spec Kit specify stage, which treats it as the authoritative statement of intent for the feature.

A run that ends `blocked` is not handed over. There is no override, and that is deliberate rather than provisional: a gate with an override is a suggestion. The workflow starts strict so that it can be loosened against pilot evidence, which is a far easier correction than tightening a gate engineers have already learned to route around.

**The specify stage is an agent slash command, not a CLI subcommand.** The pinned `specify` CLI (v1.0.6) offers `init`, `check`, `version`, `self`, `integration`, `extension`, and `preset` — nothing that runs the specify stage. That stage is `/speckit.specify` inside the agent, or `$speckit-specify` on Codex CLI and Command Code in skills mode. The handover therefore issues the command in the current session rather than shelling out, and falls back to emitting the prompt text where it cannot. Spec Kit itself is unmodified and remains independently usable.

This also means the workflow requires Spec Kit to be initialised in the target repository. `speckit-handover` reports when it is not; it never runs `specify init` unattended, because that writes agent command files and requires an integration choice belonging to the engineer.

## Deferred

Known gaps, deliberately out of scope rather than overlooked.

- **A single shell command spanning analysis and specification.** Not possible while the specify stage is an agent slash command rather than a CLI subcommand. `speckit-handover` makes it one action within an agent session, which is as close as the tooling allows. Revisit if Spec Kit ever exposes the stage on the CLI.
- **Tagging a specific lead on unresolved review findings.** `implementation-review` uses the `at-review-attention` label (JQL `labels = at-review-attention`) until that flow is shown to work.
- **Estimation support and QA planning.**
- **Project Atlas integration.** The extension point exists and is inert. See the conventions document.
- **Any override for an unresolved product gap or an open item.** Deliberately absent. The workflow starts strict, because loosening a gate after the pilot is easy and tightening one engineers have learned to route around is not. Adding an override is a recorded decision backed by pilot evidence, not a convenience.
- **A configurable critical-path definition.** D3.1 asks about the respondent completion path, which is QuestDIY-specific and correct for the current target. It moves into the configuration above only when the workflow is used outside that context.
- **Backfilling ADRs for existing architecture.** Explicitly refused. The record is forward-only and its baseline is the documentation workflow's output; reconstructing past decisions from code produces plausible fiction, not a decision record.
- **Cross-repository ADRs.** A decision spanning several services is recorded once, in the repository of the application primarily affected, listing all affected services. Pointer files in the other repositories are a later addition.
- **Routing architectural review requests automatically.** Approval is currently reported by the engineer and recorded as reported. Capturing it at source, so it is recorded rather than reported, is out of scope until the reported flow is shown to work.
- **`agentic-init` writing MCP configuration.** It reports a missing configuration; it does not write one.
