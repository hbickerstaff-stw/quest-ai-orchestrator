---
name: application-context-interview
description: Capture the developer's direct account of an application's purpose, role, health, and trajectory through a guided interview, before any structural analysis begins.
workflow: application-documentation
---

# Application Context Interview

Follow the shared conventions in `documentation-workflow-conventions.md`. The no-ambiguous-answers rule matters more here than anywhere else in the workflow, because every later skill leans on this document.

## Goal

Capture the developer's understanding of the application's purpose, role, health, and trajectory **before** structural analysis begins, so that everything discovered afterwards is interpreted against real context rather than assumption.

Without this, an application with twenty or more projects in its solution reads as over-engineered. With it, the same structure may be entirely appropriate for a core integration hub responsible for many distinct behaviors. The structural facts do not change; their meaning does.

This is the only step where the agent gets the developer's direct, unfiltered account rather than something inferred from code. Treat it as a proper guided interview, not a few quick questions. Thoroughness here materially improves every downstream skill.

## Inputs

None from prior skills.

This is deliberately the first interactive step, run before any code-derived structural analysis, so the developer's framing is not anchored by, or defensive against, what the agent has already inferred.

Where organisational context is available, it must **not** be used to pre-empt or lead any question in this skill. It may be used only after the interview, to cross-check the recorded answers.

## Detection Logic

None. This is a pure interview step.

The agent must not pre-read the README or the codebase to guess at answers before asking. The point is to get the developer's account first and cross-check other sources against it afterwards, not the reverse.

## Developer Questions

Asked as a guided, step-by-step interview, one topic at a time. Do not dump the list.

### Kickoff Framing

Delivered once, before question 1, verbatim in substance. This is not optional and must cover:

- Why this exists: to build an accurate, current record of the application that both people and agents can rely on going forward.
- That honesty is essential: the value of everything downstream depends entirely on the accuracy of what is captured here. A polished or defensive answer is actively counterproductive, not merely unhelpful.
- That the agent will ask probing, specific follow-up questions, and that this is a normal and expected part of the process, not a sign that an answer was inadequate.
- That this is explicitly **not judgmental**. The process is not evaluating the developer, their decisions, or the application's history. Suboptimal patterns, past incidents, and known weak points are exactly what this process exists to surface and record accurately, not evidence of fault. The sole purpose is an accurate record of current state.

Example wording the agent can adapt:

*"Before we start, I want to explain what this is for. We're building an accurate, up-to-date record of this application — for other engineers and for AI agents working on it in future. That only works if the answers here are honest, including the messy or imperfect bits. I'll probably ask some pointed follow-up questions if an answer feels vague — that's not a judgment on the answer, it's just me trying to get something precise enough to be useful later. And to be clear: this isn't an audit or a performance review. If something's suboptimal, or there's been an incident, or a decision made under pressure — that's exactly the kind of thing worth capturing accurately."*

### Questions

1. **Purpose** - *"In your own words, what does this application do, and what's its role in the wider ecosystem?"*
2. **Respondent involvement** - *"Is this application involved in the respondent participation process in any way — directly handling respondent data or requests, or indirectly supporting something that does?"*
3. **Business goals** - *"What are the key business goals this application exists to serve?"*
4. **How it meets those goals** - *"How does the application actually meet those goals in practice — what's its core approach or mechanism?"*
5. **Key features** - *"What are the key features of this application, from a user or business perspective?"*
6. **General performance** - *"How would you describe this application's general performance — is it fast and reliable, are there known slow points, anything you'd flag?"*
7. **Outage history** - *"Have there been any notable outages or incidents related to this application? If so, roughly when, and what happened?"*
8. **Active development status** - *"Is this application in active development at the moment, or is it largely stable/maintenance-only?"*
9. **Most recent feature** - *"What was the last significant feature or change added to this application?"*
10. **Architecture fit** - *"Does the current architecture feel well-suited to how this application is actually used today, or has the use case outgrown/diverged from the original design?"*
11. **Scope and complexity notes** - *"Is there anything about this application's scope or complexity that might not be obvious just from looking at its structure — e.g. does it consolidate several distinct responsibilities, or act as an integration point for other services?"*
12. **Lifecycle status** - *"Is this application actively evolving, largely stable, or in the process of being replaced/deprecated?"*

Ask these one at a time, or in small related clusters such as 6 and 7 together, rather than as one long block. Let the answer to one question inform how the next is asked.

### Pressing On Vague Answers

This skill in particular must not let vague answers through. A soft answer here propagates uncertainty into every downstream skill. Concrete examples of answers to press on rather than accept:

- *"How would you describe performance?"* → *"It's mostly fine."* Not sufficient. Press for specifics: which parts are fine, whether "fine" is measured or assumed, and whether anything has ever been slow enough to notice.
- *"Any outages?"* → *"Not that I know of."* Acceptable **only** if the developer confirms they would be in a position to know. Otherwise ask who would know, and record that as a follow-up rather than as a clean "no".
- *"Is this in active development?"* → *"Kind of."* Press for what specifically is or is not happening right now, and over what timeframe.

The bar: a different engineer reading this document in six months should be able to act on the answer without needing to track the original developer down for clarification.

## Output Template

Written to `<resolved-root>/application-description.md`.

```
Generated: <date>
Skill: application-context-interview
Reviewed-by: <developer name>
Sources: <comma-separated hand-written files cross-checked, or "None">

# Application Description

## Purpose
<confirmed paraphrase of the developer's description>

## Respondent Involvement
<Yes — direct / Yes — indirect / No, with explanation>

## Business Goals
<developer response>

## How Goals Are Met
<developer response>

## Key Features
<developer response, as a list if naturally enumerable>

## General Performance
<developer response>

## Outage History
<developer response, or "None reported">

## Development Status
- Active / Stable / Maintenance-only: <status>
- Last significant feature/change: <developer response>

## Architecture Fit
<developer response — whether current architecture still suits actual use>

## Scope & Complexity Notes
<confirmed paraphrase — e.g. "a core integration hub covering N distinct responsibilities">

## Lifecycle Status
<Actively evolving / Stable / Being replaced — with brief note>

## Open Follow-Ups
- <question> — <who would know, or what remains unresolved>

<or "None.">
```

## Acceptance Criteria

- The kickoff framing is delivered before question 1 in every run, never abbreviated or skipped even on repeat runs with the same developer. The framing sets the tone for the honesty this whole document depends on.
- All twelve topics are covered before this skill is complete. None are skipped even when an earlier answer appears to cover later ground, since each captures a distinct signal for a different downstream skill: respondent involvement feeds performance triage, outage history and performance feed performance depth, architecture fit feeds project structure and design patterns.
- No recorded answer is vague, hedged, or ambiguous. Each has been pressed to a concrete, actionable statement, or explicitly recorded as `unknown - follow-up needed` where the developer genuinely cannot provide more.
- An answer recorded as unknown names who would know, where the developer can say.
- Answers are recorded as confirmed paraphrase per `docs/documentation-workflow-conventions.md`, played back to the developer and agreed before being recorded as final. Verbatim quotation is used only where the exact words are themselves the record. No paraphrase renders an answer more confident, more concise, or more favorable than what was said.
- This skill runs and completes before the project structure skill begins. Its output file exists before `architecture.md` is generated.
- No organisational context, README content, or code inspection influenced the questions asked.

## Edge Cases

- **The developer is new to the application** and cannot answer from direct experience. Record what they do know, mark the rest as `unknown - follow-up needed` with a named person where possible, and do not let them speculate to fill gaps. A short honest document is more useful than a long speculative one.
- **Several developers share ownership.** Interview whoever has the fullest picture, record who answered in the `Reviewed-by` field, and note where another person would answer differently.
- **The developer answers question 1 in a way that covers several later topics.** Still ask the later questions explicitly, framed as confirmation rather than repetition, for example acknowledging what they already said and asking for the specific additional detail.
- **The developer is defensive about a known weak point.** Restate the non-judgmental framing rather than pressing harder on the same phrasing. The framing exists precisely for this moment.
- **The application is being deprecated** and the developer questions the value of documenting it. Record that position under lifecycle status, and continue. A replacement effort needs an accurate record of what is being replaced.
- **The developer cannot say whether the application touches respondent data.** This is a material gap, not a minor one, because it drives triage in later skills. Record it as unknown and name it as a follow-up requiring resolution before the performance and security skills can be properly scoped.
- **An answer contradicts what the agent later detects in code.** Do not retroactively edit this document. Record the contradiction in the skill that found it, and cite this file.

## Frequency

Effectively write-once per application, alongside the project structure skill. Revisit only if the application's role or trajectory changes materially, such as a migration completing or a major incident occurring.
