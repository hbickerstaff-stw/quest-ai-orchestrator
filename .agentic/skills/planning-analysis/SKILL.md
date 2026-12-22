---
name: planning-analysis
description: Interrogate a lead developer to turn Confluence specifications into an understood, ordered breakdown of candidate epics, mapped against the existing application. Iterative — each run starts from the existing plan, establishes what has changed, and refines only what the changes affect.
workflow: work-planning
---

# Planning Analysis

Follow the shared conventions in `development-workflow-conventions.md`. The engineer is the arbiter, confirmed paraphrase, the hedge and honest-gap rules, content safety, the self-contained question format and the read-only repository constraint are binding here and are not restated below. "Engineer" in those conventions means the lead developer running this skill.

## Goal

Help the lead reach a breakdown they can defend: what the initiative is for, what already exists, what candidate epics deliver it, in what order, and what is still unknown. The skill does not produce the plan on the lead's behalf. It reads, observes, proposes options when asked, and challenges; every scope, boundary and ordering decision is the lead's.

The skill finishes by creating each confirmed epic and its agreed tasks in Jira as detailed tickets: each carries the context, scope, current state, dependencies, risks and open questions the plan already holds, so an engineer picking it up does not need to read the plan first. It creates only what the lead has confirmed, and only once.

Out of scope: editing any existing Jira issue, writing Confluence pages, task-level design (that belongs to `task-analysis`), and the epic-level shared context recorded by `epic-initiation`.

## Inputs

- The initiative slug, from the workflow.
- Through the Atlassian MCP, read-only: the Confluence pages, spaces or labels the lead names, and any existing Jira epics they reference. Discover tool names at runtime.
- The application documentation set and the repository, read-only, for the current state.
- `specs/plans/<slug>/plan.md` and `iterations.md` from earlier iterations.
- Shared configuration in `workflows/assisted-development/WORKFLOW.md`: `interrogation.max_follow_ups` and `adr.architects.senior_architects`.

## Iteration Model

Planning is expected to take several passes. The skill is built around that rather than treating a re-run as an exception.

- **Stable identifiers.** Every scope item (`S1`), current-state finding (`C1`), candidate epic (`E1`), dependency (`D1`), risk (`R1`) and open question (`Q1`) keeps its identifier across iterations. An item that is withdrawn stays in the plan, marked `withdrawn` with the iteration and reason. Identifiers are never reused.
- **Change first.** An iteration starts by establishing what has changed, then revisits only the phases those changes affect. Settled answers are played back for confirmation, not re-asked.
- **Supersede, don't erase.** When a decision changes, `plan.md` shows the current decision and `iterations.md` records the old one, the new one and why. A changed answer is never silently overwritten.
- **Open questions carry forward.** An open question stays open until an iteration answers it. Each iteration starts by asking which open questions now have answers.
- **Alternatives are kept.** Where the lead weighed more than one approach, the ones not chosen are recorded with the reason. A later "new way of solving the problem" can then be compared with what was rejected before, and the lead can see whether the reason still holds.

## Sequence

Each phase ends with a confirmed paraphrase of its result before the next begins. On an iteration, phases not affected by the change review are skipped and listed as `unchanged` in the iteration entry.

0. **Change review** (iterations only).
	- Compare the Confluence page versions recorded in `plan.md` with the current versions, and list the pages that changed, were added or were removed. Report the sections that differ; do not interpret them yet.
	- Play back the open questions and ask which now have answers.
	- Ask: *"What has changed since the last iteration — new information, a spike result, a different approach, or a change in priority?"*
	- From the answers, propose which phases to revisit and let the lead confirm or adjust the list.
Record the confirmed purpose and each scope item (`S<n>`), with what is explicitly out of scope. Record against each scope item the Confluence page, section heading and URL it comes from, so tickets can later quote and cite the spec.
2. **Spec interrogation.** Work through the specs one at a time and list, for each:
	- gaps — behaviour a reader would need that the spec does not state;
	- conflicts — between pages, or between a page and the confirmed purpose;
	- undefined terms and assumed knowledge.
	Present the findings, then ask about each one that affects how the work is broken down or ordered. Findings that only matter for an individual task are noted for later and not pursued. Where the lead does not know, record an open question (`Q<n>`) with who could answer it.
3. **Current state.** For each scope item, use the documentation set and the repository to classify it as `exists`, `extends`, `new` or `conflicts`, citing the document or path observed. Ask the lead to confirm each classification; challenge an `exists` or `extends` where the code shows more change than described. Flag anything that looks like an architectural decision under the `adr` significance categories as a likely ADR, without deciding it.
4. **Decomposition.** Ask the lead how they would group the work into epics. Where they ask for options, propose them, each with a different basis (for example by user-visible slice, by service or by risk) and its trade-offs, and let the lead choose. For each candidate epic (`E<n>`), record its aim, the scope items it covers, and the value it delivers on its own. Challenge:
	- scope items no epic covers, or covered twice;
	- an epic whose value only appears once another ships;
	- an epic that looks much larger than the others.
	Where the count exceeds `planning.max_candidate_epics_before_flag`, say so; it does not block.
5. **Sequencing.** For each epic, ask what it depends on: technical prerequisites, enabling work, data or contract changes that must deploy first, and external teams. Record each dependency (`D<n>`) with its kind. From the dependencies, show the order, the critical path and what can proceed in parallel. Ask whether any high-risk or high-uncertainty work should move earlier — for example as a spike — and record why.
6. **Risks and unknowns.** Consolidate risks (`R<n>`) and open questions. For each, record its owner and what would resolve it — a spike, a conversation, an architect review — naming a senior architect from the configured list where an architectural decision is involved. Ask which unknowns block a candidate epic from starting.
Ask the lead whether the plan as a whole needs another iteration.
8. **Tasks.** For each `ready` epic, ask the lead to name the tasks. Where they ask for help, draft tasks from the scope items, current-state findings and dependencies the epic covers, and let the lead accept, change, merge or drop each one. For each task (`E<n>.T<m>`)
	- a scope item in the epic that no task covers;
	- a dependency that implies enabling work but has no task;
	- a task too large to be a single unit of work.
	The agreed task list is played back as a confirmed paraphrase.
9. **Ticket detail.** Gate on the hash check. For each `ready` epic, draft the full description of the epic and of each task from the Ticket Templates below. Confluence is the primary source; the plan and the application documentation set supply the rest.
	- **Refresh the sources.** Re-read, through the Atlassian MCP, every Confluence page cited by the scope items the epic covers. Where a page's version differs from the one recorded in `plan.md`, show the lead the sections that changed and ask whether the breakdown still holds before drafting. Also follow links from those pages to child pages, attached requirement tables and referenced pages in the same space, and read those that bear on the epic's scope items; record each one read in Sources.
	- **Context and description.** Build each from the spec text for the scope items the task covers: quote the relevant passages with page, section and URL, then state in the workflow's own words what is to be built and why. Add the current-state findings with their evidence from the documentation set or repository, and the dependencies, risks, open questions, likely ADRs and alternatives the plan records. A section with nothing recorded or sourced says `None recorded`; never fill a gap by inference.
	- **Acceptance criteria.** Draft criteria for each task from the spec: business rules, user-visible behaviour, validation rules, field and data definitions, error handling, permissions, and non-functional requirements the pages state. Write each criterion as a testable statement (Given / When / Then where the spec describes a flow), and cite the page and section it comes from. Never draft a criterion the spec does not support; where the spec is silent on something a tester would need, list it under Gaps instead and add or reference an open question.
	Only confirmed criteria go into the draft; an unconfirmed draft carries `STATUS: awaiting engineer confirmation`. This review shapes the draft only; the binding agreement is given per ticket at creation in step 10.
	- **Conflicts.** Where pages disagree, or a page disagrees with a confirmed plan decision, do not choose. Show both passages to the lead; record the lead's decision in the ticket with both citations, or record an open question and leave the criterion out.
	- Ask the lead for any notes they want an engineer to see that neither the spec nor the plan holds, and record them as given.
	- Challenge a task whose description would not let an engineer unfamiliar with the plan start `task-analysis` — for example an undefined term, or a current-state finding without evidence.
	- Keep each description self-contained: quote the relevant scope and spec text rather than referring to "the plan", and link Confluence sources by URL. Apply the content safety rules; reference code by path and line range, not by excerpt longer than ten lines.
	The drafts are recorded in the plan under the epic so they survive a declined confirmation.
10. **Create.**
	- Ask for the Jira project key the first time an epic is created for this initiative, and record it in `plan.md`. Ask again on a later iteration only if the lead wants a different project.
	- Show the overview first: the project, the labels, the epic and task summaries in creation order, and the dependency links. This is for orientation only and authorises nothing.
	- Create one ticket at a time — the epic, then each task with the epic as its parent, in dependency order, using the issue types in `jira_creation`. For each ticket, immediately before creating it:
		- Show the ticket exactly as it will be created: summary, full description, labels and parent. Follow the self-contained question format, so the ticket can be reviewed without scrolling back.
		- Present its acceptance criteria one by one, each with its source, and ask the lead to agree each: `agree`, `change` or `remove`. A changed criterion is played back and agreed again. The lead may add criteria, which are marked `source: lead` and agreed the same way. For the epic, review its scope and standalone value in the same way.
		- Ask the lead to agree the ticket as a whole. Create it only on explicit agreement to both the criteria and the ticket as shown; any change after agreement means showing it again. Agreement covers only that ticket; never batch agreement across tickets, and never treat silence, "looks fine" for an earlier ticket, or step 9's review as agreement.
		- Record in the plan, against the ticket, the agreed criteria, the lead's identity and the time of agreement.
		- Where the lead does not agree, do not create that ticket. Record it as `not created: criteria not agreed` with the lead's reason, and continue only if the lead chooses; tasks that depend on it are offered next only if the lead confirms. Where the epic is not agreed, create none of its tasks.
	- The labels are `labels.toolkit` and `jira_creation.label`. Each description ends with the Traceability section of its template, including `Acceptance criteria agreed by: <lead identity> — <date>`.
	- As each issue is created, record its key against its identifier. Do not wait until the end; a run that fails part way must still know what already exists.
	- Where `jira_creation.link_dependencies` is true, once both ends exist, create one link of type `jira_creation.dependency_link_type` for each recorded dependency between issues that have Jira keys — task to task, or epic to epic — with the prerequisite as the blocking issue. Record each link in the plan as it is created. Never link to an issue the plan does not record.
	- Where a creation or link fails, stop creating, report which issues and links exist and which do not, and record the failure in the iteration entry. Never retry silently, and never delete what was created.
11. **Write.** Rewrite `plan.md` from the template below, and append one entry to `iterations.md`. Neither file is written until the lead confirms the iteration summary. The Jira keys and links recorded in step 10 are kept even if the lead does not confirm the summary.

## Outputs

- `specs/plans/<slug>/plan.md` — the current position, rewritten each iteration.
- `specs/plans/<slug>/iterations.md` — appended each iteration, never rewritten.

- In Jira, one detailed epic per confirmed candidate and one detailed task per agreed task, parented to the epic, plus dependency links between them.

The skill writes only these two files and creates only those issues and links.

## Plan Template

```text
Generated: <date>
Skill: planning-analysis
Skill-Version: <version>
Initiative: <slug>
Iteration: <n>
Engineer: <lead identity>
Status: <ready | not ready>
Jira-Project: <key | not yet asked>

# Plan — <initiative name>

## Purpose
<confirmed paraphrase>

## Sources
| Page | Version read | Iteration |
|---|---|---|

## Scope
- S1 <item> — <in | out | withdrawn (iteration n: reason)> — source: <page § section, URL | unsourced>

## Current State
- C1 S1 <exists | extends | new | conflicts> — <evidence: document or path>

## Candidate Epics
### E1 <name> — <ready | not ready: Q/R ref | created> [Jira: <key | none>]
Aim: <one or two sentences>
Covers: <S refs>
Standalone value: <what ships if only this epic ships>
Alternatives considered: <approach — reason not chosen>
Tasks:
- E1.T1 <summary> [Jira: <key | none>] — <description>
  Covers: <S and C refs>   Depends on: <E.T refs | none>
  Acceptance criteria: <AC refs with source and confirmation status | To be defined in task-analysis>
  Criteria agreed: <lead identity — date | not agreed: reason>
Ticket drafts: <drafted in iteration n | not drafted>
Jira links: <blocking key → blocked key, or none>

## Order
- D1 E2 depends on E1 — <technical | enabling | deployment | external> — <reason>
Critical path: <E refs>
Parallel: <E refs>

## Risks
- R1 <risk> — owner: <name> — resolved by: <spike | conversation | architect review: name>

## Open Questions
- Q1 <question> — who can answer: <name or role> — blocks: <E refs | none>

## Likely ADRs
- <decision> — <E ref>
```

## Ticket Templates

Epic description:

```text
## Purpose
<epic aim, and how it serves the confirmed initiative purpose>

## Standalone value
<what ships if only this epic ships>

## Scope
In: <S refs with quoted text>
Out: <explicitly excluded items>

## Current state
<C refs: exists | extends | new | conflicts — evidence path or document>

## Tasks
<E.T refs with summaries, in dependency order>

## Dependencies
<D refs: depends on / blocks, kind, reason>

## Risks and open questions
<R and Q refs with owner and what resolves them>

## Likely ADRs
<decisions, with the senior architect named where one is involved>

## Alternatives considered
<approach — reason not chosen>

## Sources
<Confluence page titles, URLs and versions read>

## Traceability
Plan: specs/plans/<slug>/plan.md — <E ref> — iteration <n>
Created by: planning-analysis <version> for <lead identity>
Next: epic-initiation
```

Task description:

```text
## Summary
<what is to be done, in two to four sentences>

## Context
Epic: <E ref and name>
Why: <the business need this task serves, from the spec and confirmed purpose>
Scope covered: <S refs>
Current state: <C refs with evidence path or document>

## Specification
<quoted spec passages — page title, section, URL, version>

## Description
<what is to be built or changed, in the workflow's own words, grounded in the quoted spec>

## Acceptance criteria
- AC1 <testable statement, Given / When / Then where applicable> — source: <page § section | lead>
<or: To be defined in task-analysis>

## Gaps
<behaviour a tester would need that the spec does not state, with Q refs | None recorded>

## Dependencies
Depends on: <E.T refs or keys | none>
Blocks: <E.T refs or keys | none>

## Risks and open questions
<R and Q refs that affect this task | None recorded>

## Notes from the lead
<as given | None recorded>

## Traceability
Plan: specs/plans/<slug>/plan.md — <E.T ref> — iteration <n>
Created by: planning-analysis <version> for <lead identity>
Next: assisted-development
```

## Iteration Entry Template

```text
## Iteration <n> — <date> — <lead identity>
Trigger: <what prompted this iteration>
Pages changed: <list | none>
Phases revisited: <list>   Unchanged: <list>
Questions answered: <Q refs with one-line answer>
Decisions changed:
- <ref>: was <old>, now <new> — because <reason>
Added: <refs>   Withdrawn: <refs with reason>
Created in Jira: <ref → key, or none>   Links: <blocking key → blocked key, or none>   Creation failures: <ref and error, or none>
Next: <another iteration expected | epic-initiation on: keys>
```

## Edge Cases

| Situation | Behaviour |
|---|---|
| The lead names no Confluence source | Proceed from the lead's description; record the purpose and scope as unsourced and add an open question asking where the specification lives. |
| A Confluence page cannot be read | Report it, continue with the rest, and record an open question. Never infer the page's content. |
| A new approach replaces an earlier decision | Compare it with the alternatives already recorded for that item and show the lead any earlier reason for rejecting it; the lead decides. Record both in the iteration entry. |
| Specs change so much that the plan no longer fits | Offer to restart from phase 1 with the existing identifiers withdrawn, rather than patching. The iteration history is kept. |
| An epic in the plan already exists in Jira | Record its key and do not create it again. Changes to its breakdown belong to `epic-initiation`, not here. |
| The lead adds tasks to an epic that has already been created | Do not create them here. Record them in the plan as proposed and point the lead to `epic-initiation`, which owns the created epic's breakdown. |
| A dependency points to an epic or task not yet created | Create no link for it. Record it in the plan, and state it in the dependent ticket's Dependencies section by plan identifier. |
| The spec supports no acceptance criteria for a task | Ask the lead for criteria. If they have none, create the task with `To be defined in task-analysis` and list the missing behaviour under Gaps. |
| A cited Confluence page has changed since it was last read | Show the changed sections and ask whether the breakdown still holds before drafting; do not silently draft from the new version. |
| The lead adds a criterion that contradicts the spec | Show the conflicting passage. Record the lead's decision with both the spec citation and `source: lead`. |
| A drafted description would include a secret or personal data | Omit it, tell the lead, and reference where it lives instead, per content safety. |
| The lead declines a ticket at creation | Do not create it. Keep it in the plan as `not created: criteria not agreed` with the reason, keep its draft, and offer it again on the next iteration. Already created tickets are left as they are. |
| The lead wants to create a ticket without agreeing its criteria | Decline. Offer `To be defined in task-analysis` instead, which the lead must also agree explicitly. |
| The lead asks the skill to decide the breakdown | Decline, offer options with trade-offs, and re-ask, per "the engineer is the arbiter". |
