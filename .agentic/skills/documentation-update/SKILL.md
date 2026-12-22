---
name: documentation-update
description: Run after implementing a Jira ticket and before implementation-review, whenever the change alters behaviour, schema, integrations, patterns, tests, performance or security characteristics. Brings the application documentation set produced by the application-documentation workflow up to date with the change, so that documentation remains the single, tool-agnostic source of truth for the application. Trigger it on every ticket in the assisted-development workflow once implementation is done.
workflow: assisted-development
---

# Documentation Update

Follow the shared conventions in `development-workflow-conventions.md` for the engineer as arbiter, identity, outcomes and Jira recording, **and** `documentation-workflow-conventions.md` for everything written into the documentation set: output root resolution, never overwriting hand-written content, front matter, flag-and-justify, confirmed paraphrase and index maintenance. Neither is restated below.

## Goal

Keep the application documentation set accurate after every change, so it stays the single source of truth for the application.

The `application-documentation` workflow builds that set once. This skill maintains it ticket by ticket. Spec Kit artifacts describe one feature at one point in time and belong to one tool; the documentation set describes the application as it is now and belongs to no tool. Where the two overlap, the documentation set is authoritative, and nothing here depends on Spec Kit — it works from the change set, `task-analysis.md` and the engineer.

## Inputs

- The ticket key, mode and normalised engineer identity from earlier skills in the session, or resolved as `task-analysis` does.
- The documentation root and integration strategy recorded in `documentation-intake.md`, or `documentation/` by convention where no intake ran.
- The documentation set: `index.md`, `functional-areas/`, `database/<connection>/`, `architecture.md`, `architecture-patterns/`, `external-dependencies.md`, `testing.md`, `performance.md`, `security.md` and the rest listed in the `application-documentation` workflow.
- The change set: commits on the current branch not on the base branch, plus uncommitted changes where the engineer includes them.
- `specs/<ticket-key>/task-analysis.md`, including its `Approved Schema` section, and any `speckit:schema-approval` decisions on the ticket.

## Detection Logic

1. **Prerequisite.** Confirm the documentation set exists: a resolved root containing `index.md`. Where it does not, stop and tell the engineer the `application-documentation` workflow must run first. There is no partial fallback — writing a handful of files into an undocumented application creates a second, incomplete source of truth.
2. **Map the change to documents.** For each changed file, decide which documents describe it, using the table below and the traces recorded in `functional-areas/<area>.md`. Present the impact list — document, section, reason — and ask the engineer to confirm or correct it.
3. **Draft each update** in the owning skill's output format, changing only the sections the change affects. Present each draft for review before writing. Descriptions of what the code now does come from the code; the reasons why come from `task-analysis.md` or the engineer, recorded as confirmed paraphrase.
4. **Schema.** Every table in the approved schema is written to `database/<connection>/definitions.md` and its indexes to `indexes.md`, from the migration as implemented. Where the migration differs from the approved design, do not document either silently: say so, and leave the discrepancy to `implementation-review` (rule R-D6), recording `STATUS: awaiting developer response` against the table until it is resolved. Growth expectations are asked of the engineer as `database-documentation` asks them.
5. **Hand-written files are never edited.** Where the change makes a hand-written document inaccurate, record the discrepancy in the relevant generated file and list the hand-written file as an open item for the engineer to update themselves.
6. **Escalate structural changes.** A new functional area, a new project, or a new connection is beyond an update: tell the engineer to run the owning skill (`functional-area-mapping`, `project-structure-analysis`, `database-documentation`) incrementally, and record it as an open item until they have.
7. **Write** each confirmed update immediately. Update the front matter (`Generated` date, `Skill: documentation-update`, `Reviewed-by` the engineer), add any new file to `index.md`, and append the ticket to the file's `## Change History` section: `- <date> <ticket-key> — <one-line summary>`.
8. **No change needed.** Where the engineer confirms the change affects no document, record that and the reason. A deliberate no-change is a result, not an omission.
9. **Record** via `jira-worklog` (`step=documentation`): `pass` where every affected document is updated, `skipped` with the reason where none is affected, `gaps-found` where open items remain. List each updated file under `Decisions` and each open item under `Open items`.
10. Hand over to `change-summary`, which summarises the change for people, and then to `implementation-review`, whose documentation check now passes because the documentation set is newer than the latest commit.

| Change | Documents |
|---|---|
| Behaviour of an existing area — endpoints, handlers, jobs, UI flows | `functional-areas/<area>.md`, `functional-areas/coverage-map.md` |
| Migration, entity, table, column or index | `database/<connection>/definitions.md`, `indexes.md`, `particularities.md` where ORM usage is non-vanilla |
| External service, queue, event, configuration for an integration | `external-dependencies.md` |
| New or changed design pattern, DI registration, entry point | `architecture-patterns/<pattern>.md`, `architecture.md` |
| Tests added or changed | `testing.md` |
| Hot-path, query, caching or growth-sensitive code | `performance.md` |
| Authentication, authorisation, sensitive data | `security.md` |
| Dependencies or infrastructure | `dependencies.md`, `infrastructure.md`, `tech-stack.md` — refresh via the scan-only run |

## Developer Questions

- Missing documentation: *"I can't find an application documentation set for this repository. This workflow keeps that set up to date rather than creating it, so the `application-documentation` workflow needs to run first. Would you like to start it now?"*
- Impact list: *"From the change set, I think these documents need updating: `<document — section — reason>`. Have I missed anything, or included something that isn't affected?"*
- Draft: *"Here's the update to `<file>`: `<draft>`. Does that describe the change accurately?"*
- Why: *"The documentation should say why `<change>` was made. `task-analysis.md` records `<decision>`; is that still the reason, or did it change during implementation?"*
- Hand-written conflict: *"`<file>` is hand-written and now says `<stale statement>`, which no longer matches the code. I won't edit it. I'll note it in `<generated file>` and on the ticket — will you update it?"*

## Output Template

Updates follow each owning skill's template. Every file this skill touches gains or extends:

```text
## Change History

- <date> <ticket-key> — <one-line summary of what changed in this document>
```

## Acceptance Criteria

- Nothing is written when no documentation set exists; the engineer is directed to the `application-documentation` workflow.
- Every changed file in the change set is mapped to documents or explicitly confirmed as affecting none.
- No hand-written file is modified.
- Every table created by the change appears in `database/<connection>/definitions.md`, and any departure from its approved schema is flagged rather than documented silently.
- Every updated file has current front matter, a `Change History` entry for the ticket, and an `index.md` entry.
- No content is sourced from Spec Kit artifacts alone; every statement traces to the code, `task-analysis.md` or a confirmed engineer answer.
- The run produces exactly one `step=documentation` worklog comment.

## Edge Cases

| Case | Behaviour |
|---|---|
| Documentation set is stale beyond this change | Update only what this change affects, and record the wider staleness as an open item suggesting an incremental `application-documentation` run. |
| Area in `functional-areas/outstanding.md` | Update what the change makes clear, but do not remove the outstanding item; that belongs to `functional-area-mapping`. |
| Engineer declines an update | Record the declined document and the reason as an open item; `implementation-review` will see it. |
| Re-run on the same ticket | Update in place; add a new `Change History` line only where the document changed again. |
