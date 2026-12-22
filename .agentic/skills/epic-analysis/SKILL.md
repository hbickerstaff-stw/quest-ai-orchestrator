---
name: epic-analysis
description: The default epic analysis, for feature epics. Run when an engineer starts work on a Jira epic of new feature work, before the first task in it. Establishes the epic's aims and shared context, checks that the Jira breakdown into child tickets actually delivers those aims, surfaces gaps and refinements, and records the epic-scoped answers — including the respondent completion path and deployment ordering — once, so every task in the epic inherits them rather than re-asking them. Re-engineering epics use epic-reengineering-analysis instead.
workflow: epic-initiation
---

# Epic Analysis

Follow the shared conventions in `development-workflow-conventions.md`. The rules on confirmed paraphrase, the distinction between a hedge and an honest gap, the outcome vocabulary, the write scope, and the read-only repository constraint are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

This is the default epic analysis, used when `epic-initiation` records the epic type as `feature`. An epic whose purpose is to change how existing behaviour works internally, typically for performance, is analysed by `epic-reengineering-analysis` instead.

Establish, once per epic,

Two problems are being addressed. The first is repetition: questions whose answer is a property of the epic rather than of a task — whether the work sits on the respondent completion path, the order in which the epic's changes must be deployed — were being asked on every task, and the answers rarely changed. The second is that a task-level analysis cannot see the shape of the whole epic, so a missing ticket, a ticket that belongs in another epic, or two tickets that silently overlap are only discovered part way through delivery.

The skill is adversarial in the same way as `task-analysis`. It reads the epic, its child tickets, the framing document, the application documentation set and the codebase in order to challenge the engineer's view of the epic. It never decides the epic's aims, never decides what the breakdown should be, and never creates, edits, splits, moves or closes a Jira ticket. Every proposed change to the breakdown is a proposal the engineer takes to the people who own it.

## Inputs

- A Jira epic key, and through the Atlassian MCP: summary, description, acceptance criteria or success measures, status, linked issues, remote or Confluence links, and every child ticket with its summary, issue type, status, description, acceptance criteria, and links to other tickets.
- The linked Confluence framing document, on the epic or its parent where one exists.
- The workflow configuration in `workflows/assisted-development/WORKFLOW.md`, for field mappings, ticket levels, follow-up limits and the hot-path service list. The epic workflow deliberately shares that configuration rather than keeping a second copy that could drift.
- The application documentation set produced by the `application-documentation` workflow, read-only.
- The repository, read-only, for challenging answers.
- Any existing `specs/<epic-key>/epic-context.md` from a prior run.

## Detection Logic

### Phase 0 — Preflight and setup

1. Run the same three preflight checks as `task-analysis` — MCP present, OAuth session live, user resolvable — before anything else, and handle a failure the same way. Never default silently into a degraded run.
2. Determine the epic key: explicit argument → ask the engineer. Where the engineer gives a non-epic ticket, walk its parent chain to the epic and confirm that epic with the engineer. Confirm the epic summary before proceeding.
3. Normalise the engineer identity once, per the conventions, before any worklog call.
4. **Re-run check.** Where `specs/<epic-key>/epic-context.md` exists, read it and ask the re-run question below. A re-run always re-reads the epic and its children, because the breakdown changes during delivery, but carries forward confirmed answers rather than re-asking them. The prior file is superseded, not appended to, and is referenced in the new file's front matter.

### Phase 1 — Retrieve and gate the epic

5. Retrieve everything listed under `## Inputs`.
6. Run the epic gate checks. Each produces `pass` or `fail` with a one-line reason.

| ID | Check | Pass condition |
|---|---|---|
| E1 | Aims stated | The epic states the outcome it exists to achieve, not only a list of work. |
| E2 | Success observable | The epic has at least one success measure or acceptance criterion that could be judged met or not met. |
| E3 | Framing document present | A Confluence framing document is linked on the epic or its parent, and is readable. |
| E4 | Consistent with framing | Nothing in the epic contradicts the framing document. List any contradictions. |
| E5 | Breakdown present | The epic has at least one child ticket. |

7. Present the results as a short table and record via `jira-worklog` against the epic (`step=epic-gate`, `outcome=pass` or `gaps-found`). Gaps are routed in Phase 4 alongside the breakdown findings, not here, so the engineer takes one coherent set of proposals to product rather than two.

### Phase 2 — Aims and shared context

Run conversationally, not as a list-and-confirm, in the same manner as D1 in `task-analysis`. The questions below are the points that must be covered.

8. Work through E-A (aims) and then E-C (shared context), one question at a time, applying the acceptable-answer, rejection-pattern, follow-up limit and paraphrase-confirmation rules from `task-analysis` Phase 3 unchanged.
9. Answers in E-C are recorded as **epic-scoped**: they become the default for every task in the epic and are what `task-analysis` inherits. Make that explicit when asking, so the engineer answers for the epic as a whole and names any task that is an exception.
10. Where an answer differs for specific child tickets, record the exception per ticket key rather than averaging it into the epic answer.
11. An explicit "I don't know" is never challenged; it is recorded as an open item and routed in Phase 4.
12. After each group, record via `jira-worklog` against the epic (`step=epic-aims` and `step=epic-context`).

### Phase 3 — Breakdown review

13. Build a coverage map: each epic aim and success measure against the child tickets that deliver it. Present it as a table to the engineer.
14. Using the coverage map, the child tickets, the framing document, the documentation set and the codebase, look for and present as **observations and questions**, never as conclusions:
	- **Uncovered aims** — an aim or success measure no child ticket delivers.
	- **Orphan tickets** — a child ticket that serves no stated aim, which is either scope creep or an unstated aim.
	- **Overlap** — two tickets that appear to change the same component or behaviour.
	- **Missing enabling work** — migration, backfill, feature flag, configuration, observability, documentation update, or decommissioning work the epic's changes imply but no ticket holds. Use the E-C deployment answers to check this.
	- **Ordering and dependency** — tickets that must land in a particular order but are not linked, or links that contradict the deployment order the engineer gave.
	- **Sizing and level** — a ticket too large to be analysed as one task, or a task that is really a story, judged against the configured ticket levels.
	- **Ill-defined tickets** — a child ticket with no acceptance criteria or untestable ones, flagged so it is fixed before its own `task-analysis` rather than discovered there.
15. For each observation the engineer confirms as genuine, the agent drafts a proposed refinement — a new ticket summary and acceptance criteria, a merge, a split, a re-parent, a link, or a rewording — clearly labelled as a proposal. The engineer chooses **approve**, **edit then approve**, or **reject**, and names who it was agreed with for approval. A rejected observation is recorded with the engineer's reason.
16. The agent never creates, edits, links, moves or closes a ticket. Approved refinements are recorded so a human can apply them.
17. Record via `jira-worklog` against the epic (`step=epic-breakdown`) with the coverage summary, the approved refinements and any open items.

### Phase 4 — Routing, summary and output

18. Route every gate failure, open item and unapplied refinement. Every gap on an epic is behaviour-level under the configured ticket levels, so it routes to product; an implementation-only point raised in E-C may instead route to the engineer's lead or an architect, as in `task-analysis`.
19. Write the context file to `specs/<epic-key>/epic-context.md`, per the output template.
20. Determine the terminal outcome. `complete` only where every gate check passed or was resolved by an approved clarification, every E-A and E-C question has a confirmed answer, and no breakdown observation is still undecided. Otherwise `blocked`, with the open items listed. Approved refinements that a human has not yet applied in Jira do not block; they are listed as pending application.
21. Record the summary via `jira-worklog` against the epic (`step=summary`).
22. Tell the engineer that each task in the epic should now enter through the `assisted-development` workflow and be routed to its sub-workflow, which will inherit the epic-scoped answers, and name any child tickets flagged as ill-defined so they are fixed first.

## Developer Questions

### Setup

- Re-run: *"I analysed this epic on `<date>` and it came out as `<status>`. Since then `<N>` child ticket(s) have been added, removed or changed: `<list>`. Do you want to keep the confirmed answers and review just the changes, or start again?"*

### E-A — Aims

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| E-A1 | In two or three sentences, what does this epic exist to achieve, and for whom? | A specific user or business outcome, traceable to the epic and framing document. | |
| E-A2 | How will you know the epic has succeeded once it is live? | A named observable measure, not "it's delivered". | ✓ |
| E-A3 | What is explicitly out of scope for this epic? | Named exclusions, or a reasoned statement that none need stating. | |
| E-A4 | What is the biggest risk to the epic achieving its aim? | A specific risk and what the epic does about it. | |

### E-C — Shared context

These are asked once per epic. `task-analysis` inherits each answer for every task in the epic and does not re-ask it.

The respondent completion path in E-C1 is QuestDIY's critical path, phrased specifically for the same reason as in `task-analysis` D3.1.

| ID | Question | A good answer includes | Structured | Inherited by |
|---|---|---|---|---|
| E-C1 | Is the work in this epic on or near the respondent completion path? Which tickets, if not all? | Yes or no with the reasoning, and any per-ticket exceptions by key. | ✓ | D3.1 |
| E-C2 | Does anything in this epic need to be deployed, migrated, or backfilled in a particular order — across the epic's tickets or against other systems? | The ordering by ticket key, or a statement that none is required and why. | ✓ | D4.4 |
| E-C3 | Which services and components does the epic as a whole touch? | Each one named. | ✓ | context for D4.1 |
| E-C4 | Does the epic change any API contract, event schema, or shared data structure, and who consumes it? | Either "none", or each contract and consumer named. | ✓ | context for D4.3, D5 |
| E-C5 | Is any of this epic's work behind a feature flag, staged rollout, or release toggle? | The mechanism and who controls it, or "none" with a reason. | ✓ | context for D4.4 |

### Breakdown

- Coverage: *"Here is how I've mapped the epic's aims to its tickets. `<aim>` doesn't appear to be delivered by any of them. Is that covered somewhere I can't see, or is a ticket missing?"*
- Orphan: *"`<ticket-key>` doesn't seem to serve any of the aims you described. Is there an aim we haven't stated, or does this belong somewhere else?"*
- Enabling work: *"You said `<deployment answer>`. I can't see a ticket that holds `<migration/backfill/flag work>`. Who is doing that, and where is it tracked?"*

## Output Template

Written to `specs/<epic-key>/epic-context.md`.

```text
Generated: <date>
Skill: epic-analysis
Skill-Version: <version>
Epic: <epic-key>
Epic-Type: feature
Engineer: <engineer identity>
Status: <complete | blocked>
Supersedes: <path and date of the prior run, or "none">

# Epic Context — <epic-key>

<epic summary>

## Outcome

<complete | blocked>, <one line saying why>

## Epic Gate

| Check | Result | Reason |
|---|---|---|
| E1 Aims stated | <pass\|fail> | <reason> |
| E2 Success observable | <pass\|fail> | <reason> |
| E3 Framing document present | <pass\|fail> | <source> |
| E4 Consistent with framing | <pass\|fail> | <reason> |
| E5 Breakdown present | <pass\|fail> | <reason> |

## Aims

**<question id>. <question>**

<confirmed paraphrase>

## Shared Context

**<question id>. <question>** — inherited by <task-analysis question id>

<confirmed paraphrase of the epic-scoped answer>

Exceptions:
- **<ticket-key>** — <how this ticket differs>

## Coverage

| Aim or success measure | Delivered by |
|---|---|
| <aim> | <ticket keys, or "none"> |

## Breakdown Refinements

- **<refinement>** — <approved|rejected>, <agreed with name and role, or the rejection reason>. Status in Jira: <pending application | applied>.

## Open Items

- **<item>** — <what remains, routed to whom>
```

Omit any section with no content. Do not emit an empty heading.

## Acceptance Criteria

- No epic-scoped answer is recorded without the engineer's confirmed paraphrase.
- E-C1 and E-C2 are always asked, and every per-ticket exception is recorded by ticket key.
- Every epic aim appears in the coverage map.
- No ticket is created, edited, linked, moved or closed by the skill.
- No breakdown refinement is recorded as approved without a named approver.
- The output file is the only repository file written.

## Edge Cases

| Situation | Behaviour |
|---|---|
| The epic has a very large number of child tickets | Review the breakdown in batches grouped by aim, and say so; never sample silently. |
| A child ticket has already been analysed by `task-analysis` | Read its analysis file and use its answers to challenge, never to replace, the epic-scoped answer. Any conflict is raised with the engineer. |
| The engineer is not the epic owner | Continue, but record who owns the epic and route every refinement to them. |
| The epic is part way through delivery | Run as normal; the breakdown review covers remaining tickets, and done tickets inform the coverage map only. |
