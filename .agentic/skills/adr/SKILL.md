---
name: adr
description: Decide whether a ticket involves a significant architectural decision, write an architecture decision record in the house format by interrogating the engineer, and gate implementation on senior-architect review. Use when task-analysis flags a significant decision, when an engineer asks to write or record an ADR, when returning to record a review outcome, or when superseding an existing ADR. Not for routine design choices, which belong in task-analysis.md.
workflow: assisted-development
---

# ADR

Follow the shared conventions in `development-workflow-conventions.md`. The significance test lives in `significance-criteria.md` and is shared with `task-analysis`, so the two can never disagree about whether a ticket needs an ADR.

## Goal

Produce an architecture decision record for a **significant** architectural decision, get it through architectural review **before implementation starts**, and record the outcome on the Jira ticket.

Three things follow from that, and they shape everything below.

**This skill is a gate.** Unlike a review that reports findings, a required-but-unaccepted ADR means work should not start, in the same way an unresolved product gap stops `task-analysis`. The record exists so a senior architect sees a significant decision before effort is committed to it, not so there is a document afterwards explaining what was already built.

**It is reluctant by default.** Most tickets need no ADR. The expected rate is one or two per application per quarter. When in doubt the answer is no ADR, and the reasoning stays in `task-analysis.md`.

**The options section is the point.** An ADR listing the chosen option beside an option nobody would pick is worth less than nothing, because it launders a decision that was never really made. Writing the rejected alternative up honestly is frequently what changes the decision.

The record is forward-only. It begins the day the ADR folder is created and never reconstructs past decisions; the baseline is the documentation workflow's output. Approval is **reported, not verified** — the skill records who the engineer says approved the design, worded as a report, and does not claim to have checked.

**Requires the Atlassian MCP** for the ticket context and the worklog, per `atlassian-mcp-setup.md`. It can still write an ADR from details the engineer supplies, but must say in the ADR that the ticket could not be read.

## Inputs

| Input | Required | Notes |
|---|---|---|
| `ticket_key` | Yes | Argument, then branch name, then ask |
| `application` | Yes | The repository, or, where it holds several deployable applications, ask which. Use the name from the documentation workflow output where one exists. |
| `mode` | No | `full` or `light`; default `full` |
| `engineer` | Yes | Resolved once per run, per the identity convention |
| `supersedes` | No | An existing ADR number this decision replaces |

Read but never written: `specs/<ticket-key>/task-analysis.md` where it exists, the ticket and its parent chain, the linked Confluence framing document, existing ADRs in the folder, and the codebase.

## Detection Logic

### Phase 0 — Entry

1. Determine the ticket key, the application, and the mode.
2. Determine the entry point. A new decision starts at Phase 1. An existing ADR for this ticket with status `Proposed` means the engineer is returning from review, so go to Phase 4. A named ADR to supersede starts at Phase 1, carrying that number forward to Phase 3.
3. Load `task-analysis.md` for this ticket where it exists. Its answers on alternatives, new infrastructure, system design and cross-application impact are source material for the significance test and the draft. Present them to the engineer to confirm or extend — never copy them in silently, and expect ADR options to need more depth than the task analysis gave.

### Phase 1 — Is an ADR needed?

4. Apply the significance test from `significance-criteria.md`: at least one category **and** a failed reversal test. State which category matched, on what evidence, and the reversal result. Reasoning that stays hidden cannot be corrected.
5. Act on the outcome:
   - **Required** — continue to Phase 2. Record `step=significance`, `outcome=required`, listing the matched categories and the reversal answer.
   - **Not required** — tell the engineer the decision is recorded in `task-analysis.md` and stop. Record `step=significance`, `outcome=not-required` with the reason.
   - **Borderline** — default to not required, say so, and offer to proceed if the engineer or an architect thinks it warranted. Record the choice either way.
6. Where the test finds an ADR required and the engineer disagrees, ask them to name the senior architect who agreed none is needed. Record `outcome=not-required` with the note that the ADR was judged unnecessary by that architect, as reported. Do not argue past that point — a named architect overriding the test is the system working, not a gap in it.
7. **Frequency signal.** Count ADRs in this application's folder dated in the current calendar quarter with status `Proposed`, `Accepted` or `Rejected`. Where the count already meets or exceeds the configured expectation, tell the engineer: this would be ADR number N this quarter against an expected one or two, so is this decision significant at the level of the others? Advisory only. It never stops an ADR that meets the test.

### Phase 2 — Locate or set up the ADR folder

8. Where `.agentic-toolkit/adr.yaml` sets `adr_path`, use it and skip discovery.
9. Otherwise discover in order, case-insensitively, at the application root and then the repository root where they differ:
   1. An existing ADR folder matching the configured candidates that contains at least one numbered ADR or an ADR README. Use it.
   2. A documentation folder matching the configured candidates, preferring the one the documentation workflow writes to where that can be determined. Propose `<docs folder>/adr/`.
   3. Neither found — propose `docs/adr/`.
10. Where more than one candidate appears at the same step, list them and ask. Never guess between them; a wrongly placed ADR folder is a mistake someone has to unpick by hand later.
11. Show the proposed path and get confirmation before creating anything.
12. **First-time setup.** Where the folder does not exist, create it and write its README from the template below, filling in the start date, the application, and the path and commit of the documentation output that forms the baseline. Where no documentation output is found, say so in the README and recommend running the documentation workflow; continue regardless. Record `step=setup`, `outcome=complete` with the path created.
13. Never create ADRs for past decisions, infer decisions from code, or add a historical section. The baseline is the documentation workflow's output, and this record starts now.
14. **Numbering.** The next number is the highest in the folder plus one, zero-padded to the configured width, starting at `0001`. Numbers are never reused or renumbered, including for rejected ADRs. Filename `NNNN-<kebab-case-title>.md`, title capped at the configured length.
15. Read the titles and statuses of existing ADRs. Where any look related — same component, same capability, or a decision this one would contradict — list them and ask whether this ADR supersedes, amends, or is unrelated to each.

### Phase 3 — Draft through interrogation

16. Work through the template sections in order. For each: ask the questions, challenge vague answers, then draft the section from the answers and show it. The engineer approves, edits, or asks for a redraft. A section is not final until approved.
17. The agent drafts the prose; every fact, option, reason and name comes from the engineer, the ticket, the Confluence document, `task-analysis.md` or the codebase, and is confirmed. Never invent an option, a consulted person, a figure or a reason.
18. Vague answers get up to two follow-ups, then the question is marked open. **An ADR with any open question cannot reach `Proposed`** — it stays `Draft` and the engineer is told exactly what is missing.
19. **Options rules.** The ADR must contain at least two substantive options including the chosen one. "Do nothing or minimal change" is recorded where it is a possibility but does not count toward the two. Every option needs a specific description, at least one genuine advantage, its disadvantages, its reversibility, and the services it affects; rejected options additionally need a reason referring to the decision drivers.
20. Challenge anything that looks like a strawman: no real advantage stated, a generic rejection reason such as "too complex" or "not scalable" without specifics, or an option failing a stated constraint so obviously that nobody would have considered it. Where the engineer genuinely considered only one option, the section cannot be approved — ask what the next-best approach would have been and why it is worse.
21. **Consulted people rules.** At least one person other than the author, each with name, role, topic and date. Where the decision affects services owned by another team, their owners are listed or the section states why they were not consulted. Where the problem came from product, the product owner is listed. Names are recorded as given and not checked.
22. When every section is approved, write the file with status `Proposed`, the date, and the reviewing architect as "Pending". Tell the engineer the path, that they should commit it on their branch, and that **implementation should not start until the ADR has been reviewed**.
23. Record `step=draft`, `outcome=open`, with the ADR number, title, path, the chosen option in one line and each rejected option in one line. The open item is the architectural review.

### Phase 4 — Review and approval

24. The review is a conversation between humans — a meeting, call or async exchange with a senior architect who is satisfied with the design and understands it. This skill neither schedules nor conducts it.
25. When the engineer returns, ask for the architect's name, the date, the format, the outcome, and any conditions or changes agreed.
26. Check the name against the configured senior architects. Where it is absent, say so and ask the engineer to confirm; if confirmed, record the approval with a note that the reviewer is not on the configured list. This is a consistency check, not verification. Where the list is empty, skip the check and record that it was skipped.
27. The author cannot be the reviewing architect, except through the exception below.
28. Apply the outcome:
	- **accepted** — status `Accepted`, Review section filled.
	- **accepted with changes** — return to Phase 3 for the affected sections only, with the agreed changes as input, then set `Accepted` and list the changes in the Review section.
	- **changes requested** — return to Phase 3 for the affected sections; status stays `Proposed`; the engineer returns after a further review.
	- **rejected** — status `Rejected`, with the architect's reason recorded. Keep the file and the number. Tell the engineer the task analysis for this ticket needs revisiting.
29. On acceptance, apply any pending supersede edit. The **only** permitted change to an earlier ADR is its status line, becoming `Superseded by NNNN (<date>)`. Accepted and rejected ADRs are otherwise immutable — a changed decision gets a new ADR, never an edit to the old one.
30. Record `step=review` with outcome `approved`, `changes-requested`, `rejected` or `exception`. An approval comment must use the wording in the template below exactly, because its value depends on being unambiguous about what was and was not verified.
31. After an approval, tell the engineer implementation can start and that `task-analysis` will show the ticket ready on its next run.

### The review exception

32. The review may be skipped only where **both** hold: the author is a senior architect on the configured list, and the repository is marked greenfield — the marker file `.agentic-toolkit/greenfield.yaml` is present, written by `agentic-init --greenfield`.
33. The exception must be **claimed explicitly** by the author. Never offer it as a default, and never suggest it to anyone who does not meet both conditions. Where either fails, say the exception does not apply and the normal review is required.
34. When claimed, the ADR is still written in full. Status becomes `Accepted`, and both the header and Review section record the claim and its grounds. Record `step=review`, `outcome=exception` with the same text.
35. The exception is always visible — header field `Yes`, worklog outcome `exception` — so exceptions can be counted. The marker is the single source of truth: do not ask the engineer to confirm the application is pre-production when it is absent, and do not accept a verbal claim in its place. Its absence means the exception does not apply. Where an engineer says the application is pre-production but no marker exists, tell them the run was not initialised with `--greenfield` and that this is deliberate — the state is set once at setup rather than asserted per ADR.
36. Once the application is live, `agentic-init promote --target <path>` removes the marker and the exception stops applying to new ADRs. ADRs already accepted under it are unaffected and are not revisited.

### General

37. Write scope is the ADR folder only: its README and ADR files, plus Jira comments and labels through `jira-worklog`. Never code, the documentation output, ticket fields, or `task-analysis.md`. The skill does not commit or push; the engineer commits the ADR on their branch.
38. **Light mode** shows all questions for a section at once and follows up only on answers that fail the rules. The significance test, options rules, consulted rules, review gate and exception rules are identical in both modes. An ADR is held to the same standard regardless of who writes it.
39. Keep the engineer oriented: state the phase, and in Phase 3 which section of how many. Time is expected to be spent here — at one or two per quarter, an ADR should take real thought, and the skill does not optimise for speed of completion.
40. Where the Atlassian MCP is unavailable, write the ADR from what the engineer provides, record in the ADR that the ticket could not be read, and send worklog entries to the pending file.

## Developer Questions

Ask these as written. The options challenge is the most important question in the skill and is asked seriously, not as a formality.

### Application context

- *"Which application is this, and which part of it does this decision touch?"* — needs the application and component, and a link to the baseline documentation. Structured.

### Business problem

- *"What business problem does this solve, and for whom?"* — needs a specific user or business need, traceable to the ticket or Confluence.
- *"Why does this need solving now, and what happens if we do nothing?"* — needs a concrete consequence of inaction.

### Decision drivers

- *"What will decide between the options — volumes, performance, cost, deadlines, skills, compliance?"* — needs named drivers, quantified where possible.

### People consulted

- *"Who have you consulted on this, what about, and when?"* — needs named people with role and topic, the owners of affected services, and product where the problem came from there. Structured.

### Options

- *"What options did you seriously consider?"* — needs at least two substantive options. Structured.
- *"For each option you didn't choose: what would make someone choose it, and why didn't you?"* — needs a genuine advantage and a specific rejection reason tied to the drivers.
- *"How easily could each option be reversed later?"* — needs per-option reversibility: data migration, coordinated deploy, contract change.
- *"Which services would each option affect?"* — needs named services per option. Structured.

### Decision

- *"Which option are you choosing, and which drivers decided it?"* — needs the choice linked to named drivers.

### Consequences

- *"What does this make harder, and which trade-offs are you accepting?"* — needs at least one real downside. An answer of "none" is treated as vague: every significant decision has a cost.
- *"What are the main risks, and how will they be managed?"* — needs named risks with mitigation.
- *"What follow-up work does this create?"* — needs items, with tickets where they exist.

### Challenging

- Strawman option: *"What would make someone choose this option? If nobody would, it may not be a real alternative — is there a stronger one?"*
- Only one option: *"Then what would you have done if this approach weren't available? That's the option I need written up, along with why it's worse."*
- Only the author consulted: *"A decision at this level needs at least one other person's view. Who else has seen it — and if nobody has, that's the next step rather than something to record as done."*
- Another team's service affected, owners not consulted: *"This changes `<service>`, which `<team>` owns. Have they been consulted? If not, I need to record why not — an ADR that surprises the owning team on merge day isn't a record, it's a liability."*

Structured answers name things — services, endpoints, events, tables — per the Atlas extension point convention.

## Output Template

The ADR file, at `<adr folder>/NNNN-<kebab-title>.md`. The title states the decision as an outcome: "Serve translations from the existing content endpoint", not "Translations". Target one to three pages; completeness of options and consequences matters, length does not. No code block over ten lines, and no secrets, credentials or personal data beyond the names and roles of people consulted.

```markdown
# ADR <NNNN>: <Title — the decision, stated as an outcome>

| Field | Value |
|---|---|
| Status | <Draft / Proposed / Accepted / Rejected / Superseded by NNNN> |
| Date | <date first proposed> |
| Application | <application name, as in the documentation workflow output> |
| Feature / capability | <the feature or capability this relates to> |
| Jira | <ticket key(s)> |
| Author | <engineer> |
| Reviewing architect | <name, or Pending> |
| Review date and format | <date>, <meeting / call / async> |
| Review exception | <No, or Yes — grounds> |
| Supersedes | <NNNN, or none> |
| Affected services | <named list> |

## 1. Application context
<What the application does, in two or three sentences, and the part this decision
touches. Link to the baseline documentation rather than restating it.>

## 2. Business problem
<The problem, for whom, and why now. What happens if nothing is done. Link to the
Confluence framing document.>

## 3. Decision drivers and constraints
<What decides between the options: volume or performance requirements, cost,
deadlines, skills, compliance, consistency with existing architecture. Quantified
where possible.>

## 4. People consulted
| Name | Role | Consulted on | When |
|---|---|---|---|
| <name> | <role> | <topic> | <date> |

## 5. Options considered
### Option A: <name> (chosen)
- Description: <specific description>
- Advantages: <genuine advantages>
- Disadvantages: <disadvantages>
- Reversibility: <what undoing this would take>
- Services affected: <named services>

### Option B: <name>
- Description: <specific description>
- Advantages: <what would make someone choose this>
- Disadvantages: <disadvantages>
- Reversibility: <what undoing this would take>
- Services affected: <named services>
- Why not chosen: <reason, referring to the drivers in section 3>

### Do nothing / minimal change
- <What it would mean, and why it is not enough.>

## 6. Decision
<The chosen option and why, in terms of the decision drivers.>

## 7. Consequences
- What becomes easier: <items>
- What becomes harder, and the trade-offs accepted: <items>
- Risks and how they will be managed: <named risks with mitigation>
- Follow-up work this creates: <items, with tickets where they exist>

## 8. Review
- Reviewed by <architect> on <date> (<format>) — as reported by <engineer>
- Outcome: <outcome, and any conditions or changes agreed>
- <If applicable: Review exception claimed by <name> (senior architect). Grounds:
  <application> is a new application, not yet in production.>

## 9. Related
- <Related or superseded ADRs>
- specs/<ticket-key>/task-analysis.md
- <Confluence framing document>
```

The folder README, written once per repository at first-time setup:

```markdown
# Architecture Decision Records — <application>

This folder records significant architectural decisions for <application>.

## Where the record starts
This record begins on <date>. It does not attempt to reconstruct earlier
decisions. The baseline is the application documentation at <path>
(generated <date/commit>), which describes what the application does and how it
is structured as of that point. Each ADR here describes a change from that
baseline.

## When an ADR is written
Only for significant decisions: those that change the structure of the
application or how it relates to other applications, and that are hard to
reverse. The expected rate is one or two per application per quarter. Routine
design choices are recorded in the task analysis for the ticket, not here.

## Process
1. The ADR is drafted with the `adr` skill and committed with status Proposed.
2. It is reviewed with a senior architect before implementation starts.
3. The outcome, and the name of the reviewing architect, are recorded in the ADR
   and on the Jira ticket.

The only exception is a senior architect working on a new application not yet in
production; the exception is recorded on the ADR.

## Conventions
- Files are named NNNN-short-title.md and numbered in sequence. Numbers are never
  reused.
- Statuses: Draft, Proposed, Accepted, Rejected, Superseded by NNNN.
- Accepted and rejected ADRs are not edited. A changed decision gets a new ADR
  that supersedes the old one.
```

The approval comment wording, which must be used exactly:

```text
**Architectural review — reported by <engineer>.** ADR <NNNN> "<title>" was
reviewed by **<architect>** on **<date>** (<format>) and **accepted**.
<Conditions, if any.> This approval is recorded as reported by the engineer and
has not been independently verified by the toolkit.
```

The final sentence is not boilerplate and is not removed. It is what keeps the record honest about the difference between a report and a verification, and what makes the trail useful if an approval is ever disputed.

## Acceptance Criteria

- A ticket matching no significance category, or passing the reversal test, produces no ADR and no folder.
- A ticket matching a category and failing the reversal test produces an ADR, with the matched categories stated to the engineer.
- An ADR with any open question stays `Draft` and never reaches `Proposed`.
- An options section with fewer than two substantive options cannot be approved.
- An option with no stated advantage, or a generic rejection reason, is challenged before the section can be approved.
- A consulted section listing only the author is rejected.
- An ADR is never marked `Accepted` without either a named reviewing architect or an explicitly claimed exception.
- The author is never recorded as their own reviewing architect outside the exception.
- The exception is refused where the author is not a senior architect, or the greenfield marker is absent.
- The exception is never claimed on the strength of a verbal assurance that the application is pre-production.
- Every approval comment contains the verbatim "recorded as reported by the engineer and has not been independently verified" sentence.
- Numbers are never reused, including after a rejection.
- No file outside the ADR folder is created or modified by any run.
- No ADR is created for a decision made in the past.
- An accepted or rejected ADR is never edited except for a supersede status line.

## Edge Cases

| Case | Behaviour |
|---|---|
| Engineer asks the skill to write up ADRs for the existing architecture | Decline. The baseline is the documentation workflow's output; this record is forward-only. Offer to run the documentation workflow instead. |
| Two candidate documentation folders found | List both and ask. Never choose. |
| Existing ADR folder found with its own README | Use the folder and the existing numbering. Do not overwrite the README. |
| Senior architect list is empty | Skip the name check and record that it was skipped. The exception cannot be claimed at all, because there is no list to be on. Tell the engineer, since this is a configuration gap rather than a judgement. |
| Engineer says the application is pre-production but no greenfield marker exists | The exception does not apply. Explain that the state is set at setup with `agentic-init --greenfield`, not asserted per ADR, and that this is what makes it countable. Do not offer to create the marker mid-run. |
| Greenfield marker present but the application is plainly live | Note the mismatch and point at `agentic-init promote`. Do not silently honour a stale marker for a senior architect claiming the exception without flagging it first. |
| Engineer names a reviewer not on the list | Ask them to confirm, then record with the note that the reviewer is not on the configured list. |
| Author names themselves as reviewer | Refuse, unless the exception applies and is explicitly claimed. |
| Review outcome is rejected | Status `Rejected`, file kept, number not reused. Tell the engineer the task analysis needs revisiting. A rejected approach is useful history, not a mistake to erase. |
| Atlassian MCP write fails at the approval step | The ADR file is still updated and the entry goes to the pending file. Tell the engineer. The review happened; the record of it is what is delayed. |
| Repository holds several deployable applications | Ask which one. Record the decision in the repository of the application primarily affected, listing all affected services. |
| Decision spans several repositories | Recorded once, in the repository of the application where most of the change happens. Other repositories are not written to. |
| Engineer wants to proceed to implementation with the ADR still `Proposed` | Say no, and say why: the review exists to catch a significant decision before effort is committed, so proceeding first makes the review decorative. |

## Frequency

Once per significant decision, not once per ticket. The expected rate is one or two per application per quarter. A skill triggering more often than that is being applied to decisions that belong in the task analysis instead.
