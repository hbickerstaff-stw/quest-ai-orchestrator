---
name: task-analysis
description: Run before starting work on a Jira ticket or before the Spec Kit specify stage. Gates whether the ticket is well enough defined to start, routes any gaps to product or to a lead and architect, and interrogates the engineer until the design has no unresolved ambiguity. Trigger it whenever an engineer is about to begin implementation on a ticket.
workflow: feature-development
---

# Task Analysis

Follow the shared conventions in `development-workflow-conventions.md`. The rules on confirmed paraphrase, the distinction between a hedge and an honest gap, the outcome vocabulary, the write scope, and the read-only repository constraint are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Decide whether a ticket is ready to be worked on, and make sure the engineer has thought through the change before they start building it.

The skill is adversarial by design. It challenges answers using what it can see in the ticket and the codebase, and it refuses vague ones. What it never does is supply an answer. An analysis the agent filled in proves nothing about whether the engineer understands the change, and the whole value of the output rests on that.

It is also strictly read-only against the repository apart from its own output file. Implementation is not this skill's job, and the temptation to start it is refused explicitly.

## Inputs

- A Jira ticket key, and through the Atlassian MCP: summary, issue type, description, acceptance criteria, status, the parent chain up to epic, linked issues, sub-tasks, and remote or Confluence links on the ticket **and** each ancestor.
- The linked Confluence framing document.
- The workflow configuration in `WORKFLOW.md`, for field mappings, ticket-level routing, and follow-up limits.
- The repository, read-only, for challenging answers.
- The application documentation set produced by the `application-documentation` workflow (root resolved from `documentation-intake.md`), read-only. It is the first place to look when challenging an answer — `functional-areas/` for existing behaviour and endpoints, `database/` for existing tables, `architecture-patterns/` for house patterns. Where it is absent, say so at preflight: the workflow expects the documentation workflow to have run first, and the engineer chooses whether to continue on the code alone.
- Any existing `specs/<ticket-key>/task-analysis.md` from a prior run.
- The epic context file `specs/<epic-key>/epic-context.md`, written by the `epic-initiation` workflow, where the ticket's parent chain reaches an epic and the file exists.

## Detection Logic

### Phase 0 — Preflight and setup

1. **Run the preflight check first, before anything else.** An engineer must not be taken through ticket identification and a re-run conversation only to discover a prerequisite is missing. Three checks, each `pass` or `fail` with a one-line reason:
   - The Atlassian MCP server appears in the available tool list.
   - The OAuth session is live — a read call against the target ticket succeeds rather than returning an authentication challenge.
   - The authenticated user can be resolved.

   There is deliberately no permission check. Engineers already hold rights well beyond what the workflow uses, so a permissions failure would indicate an account problem rather than a setup gap, and checking for it would fail on no real run while adding a call to every one.

2. Where preflight fails, follow the table in `## Edge Cases`. Never default silently into a degraded run.
3. Determine the ticket key: explicit argument → current git branch name matching `[A-Z][A-Z0-9]+-\d+` → ask the engineer. Confirm the ticket summary with the engineer before proceeding.
4. Determine the mode. Explicit argument wins; otherwise `full`. Mode is recorded on every worklog entry.
5. Normalise the engineer identity once, per the conventions, before any worklog call.
6. **Re-run check.** Where `specs/<ticket-key>/task-analysis.md` exists, read it and ask the re-run question below. Picking up from unresolved items re-runs Phase 1 in full, because the ticket may have changed, but carries forward confirmed answers from Phase 3 rather than re-asking them. Starting again discards the prior answers. Either way the prior file is superseded, not appended to, and the prior run is referenced in the new file's front matter.

### Phase 1 — Retrieve and gate the inputs

7. Retrieve everything listed under `## Inputs` from the ticket and each ancestor.
8. Retrieve the linked Confluence framing document. Look on the ticket first, then walk up the parent chain. The nearest one found is used, and its source — the ticket, or which ancestor — is recorded.
8a. **Epic context.** Where the parent chain reaches an epic, look for `specs/<epic-key>/epic-context.md`. Where it exists, its Shared Context answers are inherited per `## Epic-Scoped Questions` below, and its Aims and Coverage are used to challenge D1 answers. Where the epic context file is `blocked`, say so and name its open items, but continue. Where the ticket is in an epic and no epic context file exists, tell the engineer that the `epic-initiation` workflow captures these answers once for the whole epic, and ask whether to stop and run it first or continue and answer the epic-scoped questions for this ticket alone.
9. Run the gate checks. Each produces `pass` or `fail` with a one-line reason.

| ID | Check | Pass condition |
|---|---|---|
| G1 | Acceptance criteria present | At least one acceptance criterion exists in the mapped field or the description section named in config. |
| G2 | Acceptance criteria testable | Every criterion describes an observable result that could be judged pass or fail. Criteria such as "works correctly", "is fast", or "handles errors" fail unless quantified or made observable. |
| G3 | Requirements present | The ticket states what must be done, not only the desired outcome. |
| G4 | Requirements trace to criteria | Every requirement is covered by at least one criterion, and every criterion is justified by at least one requirement. List any orphans on either side. |
| G5 | Framing document present | A Confluence framing document is linked on the ticket or an ancestor, and is readable. |
| G6 | Consistent with framing | Nothing in the ticket contradicts the framing document. List any contradictions. |

10. **G4 requires engineer confirmation before it is recorded as a failure.** Tracing requirements to criteria is a judgement call on real ticket prose and is the check most likely to produce a false positive. Present the orphans found and ask whether they are genuine gaps or an artefact of how the ticket is written. The engineer's answer decides the result. No other gate check needs this.
11. Gate checks are identical in `full` and `light` mode. An ill-defined ticket is a problem regardless of engineer experience.
12. Present the results as a short table and record via `jira-worklog` (`step=input-gate`, `outcome=pass` or `gaps-found`). If every check passes, go to Phase 3; otherwise go to Phase 2.

### Phase 2 — Route and resolve gaps

Entered from Phase 1 on a failed gate check, and from Phase 3 on a gap raised during interrogation or an honest "I don't know". The logic is identical in both cases.

13. Classify each gap. The agent proposes a classification with a one-line reason; the engineer confirms or changes it.
	- **Behaviour gap** — what the system should do, for whom, or why, is unclear.
	- **Implementation gap** — the intended behaviour is clear, but technical detail is missing.
14. Route each gap by the ticket's level, per the workflow config:

| Ticket level | Behaviour gap | Implementation gap |
|---|---|---|
| Implementation-level (default: Task, Sub-task) | Product | Engineer with their team lead and/or an architect |
| Behaviour-level (default: Story, Epic, and any type not listed) | Product | Product |

	At task level an engineer working with their lead or an architect can usually close a technical gap. Anything that changes intended behaviour, or any gap on a story or above, needs product.

15. For each gap the agent **drafts** a proposed clarification — a rewritten, testable acceptance criterion, or the missing requirement — clearly labelled as a proposal.
16. The engineer must, per clarification, choose **approve**, **edit then approve**, or **reject**. For approval they also name who it was agreed with. A clarification is never recorded as approved without that name.
17. The agent never silently fills a gap, assumes an answer, or proceeds as though a gap were closed.
18. Record approved clarifications via `jira-worklog` (`step=routing`, `outcome=resolved`). Record unresolved gaps with `outcome=gaps-found`, listing who each is routed to. The skill does not edit the ticket description or acceptance criteria; a human applies them.
19. If any gap routed to product is unresolved, stop with terminal outcome `blocked`, tell the engineer work should not start, and say what is needed. This applies whether the gap arose in Phase 1 or Phase 3.
20. If all gaps are resolved, continue — to Phase 3 when entered from Phase 1, or back to the question that raised the gap when entered from Phase 3.

### Phase 3 — Interrogation

21. Work through the domains below in order, asking one question at a time.
22. An answer is **acceptable** only if it is specific to this change, states a decision, and gives a reason. Where a question is marked structured, the answer must name concrete items — services, endpoints, events, tables, queues — or explicitly state "none" with the reason. Every acceptable answer is paraphrased and confirmed before it is recorded.
23. An explicit "I don't know" is never challenged. Confirm what specifically is unknown, classify it as a behaviour or implementation gap, route it through Phase 2, then return and re-ask the question.
24. An answer is **vague** and must be challenged if it matches a rejection pattern:
	- Hedging: "should be fine", "probably", "I think so", "shouldn't be an issue", "hopefully".
	- Deferral: "we'll see", "handle it later", "figure it out during implementation".
	- Appeal to habit: "the usual way", "same as before", "standard approach", with nothing specific named.
	- Dismissal without reason: "N/A", "not relevant", or "no" to a risk question, with no justification.
	- Unquantified performance claims: "fast enough", "small", "not much data".
	- Delegation to the agent: "whatever you think", "you decide".
25. When challenging, quote the vague part, say why it is not sufficient, and ask a narrower follow-up. Two follow-ups per question maximum.
26. If the answer is still vague after two follow-ups, mark the question `open`. A run cannot reach `complete` while any question is open; it ends `blocked` with the open items listed.
27. Where an answer reveals that the acceptance criteria do not cover a case — which D2.4 is designed to surface — enter Phase 2 routing inline. A product gap raised here stops the run with the same `blocked` outcome as one raised in Phase 1.
28. Use repository and ticket context to **challenge**, never to answer. Present findings as observations and questions; the engineer states the decision in their own words.
29. A whole domain may be skipped only if the engineer states why it does not apply. Record the reason and the outcome `skipped`. A bare "N/A" is a rejection pattern, not a reason.
30. **D1 is run conversationally, not as a list-and-confirm.** Talk through the problem, the simplest change, and the alternatives as a discussion, following the engineer's reasoning where it goes rather than reading five questions in order. This domain is where the skill earns its value, and a static list will not surface what a conversation does. The remaining domains may be run as a question sequence.
31. **D5 is conditional.** It runs only where D4.3 identified a change to an API contract, event schema, or shared data structure, or where the engineer asks for it. Otherwise record it `skipped`, with the reason "no contract, event, or shared data change identified in D4.3".
32. After each domain, record via `jira-worklog` (`step=interrogation:<domain>`) with the decisions made and any open items.
D3, D4 and D5 run only where the change touches their subject — a database or cache change for D3 (always, where a table is added), a cross-component

### Phase 4 — Significance, summary and handover

34. Apply the significance test from `significance-criteria.md`, using the answers to D1.4, D3.1, D3.3, D4.1–D4.3 and D5.1–D5.3. The file is shared with the `adr` skill deliberately: one definition, so a ticket cannot be judged significant by one skill and routine by the other.
35. Where an ADR is required and no `Accepted` ADR exists for this ticket, hand off to `adr`. The terminal status becomes **`not ready — ADR pending review`**, and the summary tells the engineer implementation should not start until the ADR is accepted. There is no override past this other than the review exception or an architect's judgement that no ADR is needed, both of which `adr` owns.
36. On a re-run, where an `Accepted` ADR exists for this ticket — found by ticket key in the ADR header — the status may become `ready`, and the analysis file links to the ADR. The re-run does not repeat interrogation for domains already complete.
37. Write the analysis file to `specs/<ticket-key>/task-analysis.md`, per the output template.
38. Determine the terminal outcome. `complete` only where every gate check passed or was resolved by an approved clarification, no gap is unresolved, no question is open, and no ADR is pending. Any unresolved gap, open item, or pending ADR gives `blocked`. A run that proceeded without MCP access reaches at most `ready (ungated)`.
39. Record the summary via `jira-worklog` (`step=summary`) with the terminal outcome. Where an ADR is pending, it is named as the open item.
40. Hand over to `speckit-handover`, which owns the gate on the terminal outcome, the specify invocation, and the feature-directory reconciliation. Pass the analysis path, the ticket key, the terminal status, and the normalised engineer identity. Do not compose or issue a specify invocation here — one gate in one place is the point.
41. Where `speckit-handover` is unavailable, tell the engineer where the analysis is and that it should be given to the specify stage, and say plainly that the gate was not applied. Do not present an unhanded-over run as complete.

## Developer Questions

### Setup

- Re-run: *"I analysed this ticket on `<date>` and it came out as `<status>`. `<N>` item(s) were left unresolved: `<list>`. Do you want to pick up from those, or start again from the gate?"*

- G4 confirmation: *"Tracing the requirements against the criteria, I found `<orphans>` on one side and `<orphans>` on the other. That check misreads a ticket fairly often, so I'd rather you decided. Are those genuine gaps, or just how the ticket is written?"*

### Epic-Scoped Questions

D3.1 and D4.4 are properties of the epic rather than of a single task, so they are asked once per epic by `epic-analysis` (E-C1 and E-C2) rather than on every task.

- Where an epic context file exists and holds a confirmed answer, the question is **not asked**. Play the inherited answer back in one line — including any exception recorded for this ticket key — and ask only whether this ticket changes it: *"The epic records `<answer>` for `<question>`. Does this ticket change that?"* A plain "no" is acceptable here and is not a rejection pattern, because the reasoning was already given at epic level. A "yes" means the question is asked in full and the answer is recorded as a ticket-level exception.
- Where the ticket has no epic, or the engineer chose to continue without an epic context file, ask the question in full as below.
- An inherited answer is recorded in the analysis file and worklog as `inherited from <epic-key>`, so the trail shows where the decision was made.

E-C3 to E-C5 are context only: they inform the challenge on D4.1, D4.3 and D5 but do not replace those questions, because the answers are specific to each task.

### D1 — Problem and simplicity

Run as a conversation, not a list. These are the points that must be covered, not a script to read.

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| D1.1 | In one or two sentences, what problem does this change solve, and for whom? | A specific user or system need, traceable to the ticket. | |
| D1.2 | What is the simplest change that would meet the acceptance criteria? | A concrete approach, not a category. | |
| D1.3 | What alternatives did you consider, and why did you reject the simpler ones? | At least one real alternative and a specific reason. | |
| D1.4 | Does this introduce any new infrastructure, pipeline, storage, or integration point? If so, why can't the existing stack do it? | Either "none", or each new item named with the reason existing components are insufficient. | ✓ |
| D1.5 | Is there an existing service, endpoint or component that already does something similar? | Named candidates checked, or a statement of how the engineer checked. | ✓ |

### D2 — Corner cases and failure

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| D2.1 | What inputs or states fall outside the normal path — empty, missing, duplicate, very large, malformed, concurrent? | Specific cases for this change and the intended behaviour for each. | |
| D2.2 | What happens if this runs twice, partially fails, or is retried? | An idempotency position and recovery behaviour. | |
| D2.3 | What happens if a dependency is slow or unavailable? | The named dependency and the degraded behaviour — fail, degrade, queue, retry. | ✓ |
| D2.4 | Which acceptance criteria do these corner cases affect, and are any cases not covered by the criteria? | A mapping, plus any gaps. Gaps enter Phase 2 routing. | |

### D3 — Performance

The respondent completion path in D3.1 is QuestDIY's critical path. The phrasing is deliberately specific rather than a generic "critical path", because an engineer on this product knows exactly what it means and a generic term invites a generic answer. If the workflow is ever used outside QuestDIY, this becomes a configured definition rather than a fixed phrase.

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| D3.1 | Is this on or near the respondent completion path? *Epic-scoped — inherited from E-C1 where available.* | Yes or no with the reasoning. If yes, the rest of this domain carries heightened scrutiny. | |
| D3.2 | What data volumes and request rates will this handle, now and at expected growth? | Numbers or orders of magnitude, with a source or basis. | |
| D3.3 | What database access does this add or change — tables, queries, indexes, transaction scope? | Named tables and the index each query relies on. | ✓ |
| D3.4 | Does this use caching, for example Redis? If so, what is the TTL and what happens if the cache is unavailable? | A TTL with a reason, and behaviour that degrades rather than breaks. | |
| D3.5 | Does this add any new database tables? If so, what is each table's design? | Either "none", or each table named with its columns, types, nullability, keys, foreign keys and indexes. Where named, the design needs explicit approval — see below. | ✓ |

**Schema approval.** Where D3.5 names a new table, play back the design as a table and ask the engineer to approve it explicitly. Only an unambiguous statement of approval of the design as presented counts; "looks fine", "go ahead" or silence is challenged as a hedge. A design not yet settled is an honest gap, not a failure: record it as an open item "schema for `<table>` awaiting approval", which `speckit-progression` closes at the plan stage. The approved design is written to the analysis file under `Approved Schema`, and read later by `speckit-progression` and `implementation-review`. The agent never approves on the engineer's behalf and never drafts a design and records it as theirs. D3 cannot be skipped in light mode where the change adds a table.

### D4 — System design and integration

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| D4.1 | Which services and components does this change touch directly? | Each one named. | ✓ |
| D4.2 | What calls this, and what does it call? | Named callers and callees, including anything asynchronous. | ✓ |
| D4.3 | Does this change an API contract, an event schema, or a shared data structure? | Either "none", or the contract named and the change described. Determines whether D5 runs. | ✓ |
| D4.4 | Does anything need to be deployed, migrated, or backfilled in a particular order? *Epic-scoped — inherited from E-C2 where available.* | The ordering, or a statement that none is required and why. | ✓ |
| D4.5 | How would you know this is working in production, and how would you know it had broken? | A named signal — log, metric, alert, dashboard — not "we'd hear about it". | ✓ |

### D5 — Cross-application impact

Runs only where D4.3 identified a contract, event, or shared data change, or where the engineer asks for it.

| ID | Question | A good answer includes | Structured |
|---|---|---|---|
| D5.1 | Which other applications or services consume the thing you are changing? | Each consumer named, and how the engineer established the list. | ✓ |
| D5.2 | Is the change backward compatible? If not, what is the migration path for each consumer? | A compatibility position per consumer, with a path where it breaks. | ✓ |
| D5.3 | Who owns each affected consumer, and have they been told? | Named owners and the state of the conversation. | ✓ |

These are the questions Project Atlas will later be able to pre-fill or verify from the dependency graph. Until then the engineer answers them from their own knowledge and the codebase, and the answers stay structured so that integration is a swap rather than a redesign.

### Challenging

- *"You've said `<quoted vague phrase>`. That tells me the outcome you expect but not the decision behind it, so I can't record it. Specifically: `<narrower question>`?"*

- Delegation: *"That's the decision I need from you rather than one I can make. What I can tell you is `<observation from the code or ticket>`. Given that, what's your call?"*

- Contradicted by the codebase: *"There's an existing `<component>` at `<path>` that appears to already do `<thing>`. Why isn't that the answer here?"*

## Output Template

Written to `specs/<ticket-key>/task-analysis.md`.

```text
Generated: <date>
Skill: task-analysis
Skill-Version: <version>
Ticket: <ticket-key>
Engineer: <engineer identity>
Status: <ready | not ready | not ready — ADR pending review | ready (ungated)>
Supersedes: <path and date of the prior run, or "none">
Epic-Context: <path to specs/<epic-key>/epic-context.md, or "none">

# Task Analysis — <ticket-key>

<ticket summary>

## Outcome

<complete | blocked>, <one line saying why>

## Input Gate

| Check | Result | Reason |
|---|---|---|
| G1 Acceptance criteria present | <pass\|fail> | <reason> |
| G2 Acceptance criteria testable | <pass\|fail> | <reason> |
| G3 Requirements present | <pass\|fail> | <reason> |
| G4 Requirements trace to criteria | <pass\|fail> | <reason, and the engineer's confirmation> |
| G5 Framing document present | <pass\|fail> | <source: the ticket, or which ancestor> |
| G6 Consistent with framing | <pass\|fail> | <reason> |

## Clarifications

- **<clarification>** — approved by <name>, agreed with <role>. Applies to <criterion or requirement>.

## <Domain> — <name>

**<question id>. <question>**

<confirmed paraphrase of the engineer's answer>

Decision: <the decision, and the reason given, or "inherited from <epic-key>">

## Skipped Domains

- **<domain>** — <the engineer's stated reason>

## Approved Schema

- **<table>** — approved by <engineer> on <date>

  | Column | Type | Nullable | Notes (PK, FK, index) |
  |---|---|---|---|
  | <column> | <type> | <yes\|no> | <notes> |

## Open Items

- **<question id>** — <what remains unanswered, and what would close it>

## Unresolved Gaps

- **<gap>** — <behaviour|implementation>, routed to <who>, raised in <phase>

## Architectural Significance

<Matched categories and the reversal test result, or a statement that no category
matched.>

- **ADR**: <required | not required | accepted>
- <Where required: the ADR path and its status, or a note that it has not been
  drafted yet.>
- <Where not required: the reason, or the architect who judged it unnecessary.>
```

Omit any section with no content. Do not emit an empty heading.

## Acceptance Criteria

- A ticket missing acceptance criteria never reaches Phase 3 without an approved clarification.
- A gap on a story is always routed to product.
- A vague answer is always challenged and is never recorded as a decision.
- No new table is recorded under `Approved Schema` without the engineer's explicit approval of the design as played back.
- An honest "I don't know" is never challenged and is always routed as a gap.
- No answer is recorded without a paraphrase played back and confirmed.
- No clarification is recorded as approved without explicit engineer approval and a named person it was agreed with.
- Every phase produces a worklog comment.
- A run with any open item or unresolved gap terminates `blocked`, never `complete`.
- A ticket whose change meets the significance test hands off to `adr` and terminates `not ready — ADR pending review`.
- A ticket whose change meets no significance category proceeds to the specify handover without an ADR.
- A re-run on a ticket with an `Accepted` ADR reaches `ready` and links to that ADR.
- A run without MCP access terminates at most `ready (ungated)`.
- A run started with no Atlassian MCP configured stops and reports the prerequisite; it never silently enters the degraded path.
- An MCP failure occurring after the gate has passed does not downgrade the run to `ready (ungated)`.
- An expired OAuth session is reported as such, never as a missing prerequisite or a Jira outage.
- No ticket field, status, or assignee is modified by any run, despite the account holding permission to do so.
- No credential or token appears in any generated file.
- No repository file other than `specs/<ticket-key>/task-analysis.md` is modified by a run.
- A run against a ticket for which a similar endpoint already exists surfaces that alternative in D1.

## Edge Cases

### Atlassian MCP

| Case | Detection | Behaviour |
|---|---|---|
| **Never configured** — the server is absent from the tool list | Preflight check 1 fails | **Stop and report.** State that the Atlassian MCP is a prerequisite and point at `atlassian-mcp-setup.md`. Offer an ungated run only as an explicit choice the engineer makes, having been told what it costs. Do not default into it. |
| **Never authenticated** — registered, but the OAuth flow has not been completed | Preflight check 2 returns an authentication challenge | Say so and offer to retry once signed in. Do not report it as missing. |
| **Session expired** — previously authenticated, token no longer valid | An authentication error on any call | Say the session expired and offer to resume. Never report it as missing, unauthorised, or an outage. |
| **Configured but failing** — present and authenticated, but unreachable | Preflight check 3 fails, or a call fails mid-run | Report the specific failure and what it blocks. At preflight, offer the degraded path. Mid-run after the gate has passed, continue and let `jira-worklog` route writes to the pending file; the gate result already obtained stays valid and the run is **not** downgraded to `ready (ungated)`. |

A silent downgrade trains engineers to accept an ungated run as normal, when the fix is a setup step they complete once and never revisit. That is why the cases are separated.

### Other

| Case | Behaviour |
|---|---|
| Headless or CI invocation | Decline. The SSO flow needs an interactive browser and the skill is an interview. Do not hang waiting on an unreachable prompt. |
| No framing document anywhere on the parent chain | G5 fails. Route as a behaviour gap. |
| Ticket type not listed in the config | Treated as behaviour-level, so any gap routes to product. Bugs fall here by default. |
| Engineer approves a drafted criterion and asks the agent to apply it to the ticket | Decline. Record the clarification as a comment; the engineer updates the ticket. The account has permission to do it, which is exactly why the refusal has to be deliberate. |
| Engineer asks the skill to start implementing | Decline. The skill is read-only against the repository apart from its own output. |
| Ticket already has a `complete` analysis and the engineer wants to proceed | Offer to skip straight to the specify handover rather than re-running the analysis. |
| Significance test matches but the engineer disagrees | Hand off to `adr`, which owns the architect-override path. Do not resolve the disagreement here; two skills making the same judgement independently is how they drift apart. |
| ADR for the ticket exists with status `Proposed` | Still not ready. A drafted ADR is not a reviewed one, and the gate is the review. |
| A run ends `blocked` on a ticket in an active sprint | No status transition, no assignee change, no field edit. Comments and labels only. |

## Frequency

Once before starting work on a ticket, and again whenever the ticket materially changes or previously unresolved items are ready to close. Not on every commit, and not as a routine check over a backlog.
