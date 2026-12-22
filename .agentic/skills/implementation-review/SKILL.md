---
name: implementation-review
description: Run this whenever an engineer has finished implementing a Jira ticket, is about to open or update a pull request, or asks for a review of their change. Checks the change against the ticket's acceptance criteria and the team's architecture and performance rules, then asks the engineer to justify anything that stands out, recording every finding and its outcome on the ticket. Never blocks the pull request; unresolved points are made visible for code review. Trigger it before every pull request on a ticket in the assisted-development workflow.
workflow: feature-development
---

# Implementation Review

Follow the shared conventions in `development-workflow-conventions.md`. The engineer is the arbiter, the hedge and honest-gap rules, the write scope, content safety and the read-only repository constraint are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

Supporting files, read at the start of every run:

- `config.yaml` — thresholds, path patterns, exclusions. A repository may override any value in `.agentic-toolkit/review.yaml`; repository values win.
- `references/architecture-rules.md` — the rules, their rationale, exception routes and approvers.
detection guidance for C1–C13.
- `references/tone-guide.md` — how findings are phrased.
- `references/rejection-patterns.md` — vague-answer patterns shared with `task-analysis`.

## Goal

Check the change against the ticket's acceptance criteria and the architecture rules, and ask the engineer to justify anything that stands out, so the engineer has properly read and owns the work — including code an agent wrote.

The skill **never blocks development**. Code review by a lead remains the gate. The job here is to make sure anything questionable has been discussed and is visible on the Jira ticket when the lead reviews the change.

Principles, in addition to those of `task-analysis`:

- **Collaborative, not accusatory.** Report what was observed and ask for the reasoning. Never declare a violation.
- **Justify, don't explain.** The engineer justifies the decisions in the change. The agent does not explain or defend code on the engineer's behalf.
- **Visible, not blocking.** Unresolved points are recorded on the ticket for code review. They do not stop the engineer.
- **Rules are drafts in the open.** `architecture-rules.md` is the first written form of the team's standards and is expected to change.
- **Focus effort.** The engineer is questioned only about what the checks flagged, plus two standing questions. Clean code does not generate questions.

Out of scope: automatic code fixes, tagging a specific lead, estimation and QA planning.

## Inputs

- A Jira ticket key and mode (`full` or `light`, default `full`).
- Through the Atlassian MCP: the ticket and its acceptance criteria, using the field mapping in `WORKFLOW.md`. Discover tool names at runtime.
- Git, read-only: the change set of the current branch against the base branch, and per-commit file counts.
- The repository, read-only: changed code, tests and migrations.
- The application documentation set, kept current by `documentation-update`, for the codebase's existing patterns.
- `specs/<ticket-key>/task-analysis.md` where present, including any approved schema design recorded there or in the Spec Kit feature directory.

## Detection Logic

### Entry

1. Determine the ticket key: explicit argument → current git branch name matching `[A-Z][A-Z0-9]+-\d+` → ask. Determine the mode: explicit argument, otherwise `full`. The review runs for both tracks; mode only changes how questions are presented. Normalise the engineer identity once, per the conventions.
2. **Documentation check.** Confirm `documentation-update` has run for this change: the application documentation set (root resolved from `documentation-intake.md`, per `config.yaml`) has files newer than the latest commit on the branch, and the ticket has a `step=documentation` comment. If not, ask the engineer to run it first. If they choose to continue without it, proceed and record that on the ticket. Open items from that run are listed in the summary for the reviewer.
3. **Change set.** All commits on the current branch not on the base branch (`git.base_branch`, default `main`). If there are uncommitted changes, ask whether to include them.
4. Retrieve the acceptance criteria and, if present, `task-analysis.md` for this ticket, plus the approved schema design where the workflow recorded one (see `speckit-progression`).

### Phase 1 — Checks

5. Run checks C1–C13 from
6. Each finding has: `id` (`F1`, `F2`, …), `rule` (from `architecture-rules.md`), `location` (file and line range, or commit hash), `observation` (factual), `why_it_matters` (one sentence from the rule's rationale), and `question`.
7. Classify each finding as **needs discussion** (goes to Phase 2) or **for information** (shown in the summary, not questioned — for example new tests not traced to any criterion).
8. Where one rule produces more than `interrogation.group_same_rule_findings_over` findings (default 5), group them into one finding listing every location, and ask about the pattern rather than each instance.
9. Present a short overview: which checks ran, which were not applicable, the count of findings in each class, and the acceptance-criteria coverage table. Finding count is not a score and is never presented as one.
10. Record via `jira-worklog` (`step=checks`, `outcome=pass` where there is no needs-discussion finding, otherwise `gaps-found`) with the `findings` list.

### Phase 2 — Discussion

11. Before the findings, ask the two **standing questions**, in both modes, on every run. Vague answers are challenged per `rejection-patterns.md`. SQ2 is recorded factually; it is not a judgement.
	- **SQ1** *"Which part of this change are you least confident about, and why?"*
	- **SQ2** *"Which parts of this change were written mainly by an agent, and have you read those parts in full?"*
12. Take each needs-discussion finding in turn, in three parts: **what I noticed**, **why it can matter**, and **a question** — phrased per `tone-guide.md`. State the phase and how many findings remain.
13. An answer is acceptable if it gives a specific reason for this change. For a rule with an exception route requiring approval, a valid justification is the documented exception condition **and** the name of the lead or architect who agreed it. For **R-D6** (new tables), a valid justification is the engineer's explicit approval of the schema as implemented — see *Schema approval* below.
14. If an answer is vague or does not address the rule's rationale, push further: explain the concern in more detail from the rationale and ask a narrower question. Follow-ups never escalate in tone. At most `interrogation.max_follow_ups` (default 2) per finding.
15. Each finding ends in exactly one outcome:
	- **justified** — the reasoning holds. Recorded as a decision, with the approver where the rule needs one.
	- **changed** — the engineer decides to change the code. After the change, re-run the relevant check on the affected files only.
	- **withdrawn** — the engineer shows it is a false positive and the agent agrees. Recorded so detection can be tuned.
	- **unresolved** — after the follow-up limit, the justification still does not address the concern. Recorded neutrally for code review.
16. Never accept a finding as justified because the engineer is persistent or senior. Never press beyond the follow-up limit; record it `unresolved` and move on.
17. After each finding, record via `jira-worklog` (`step=finding:<id>`, `outcome=<justified|changed|withdrawn|unresolved>`) with the rule ID, the engineer's reasoning in their own words, and the single-item `findings` list.
18. **Light mode:** show all needs-discussion findings at once as a list; the engineer answers in a single pass; follow up only on answers that are vague or do not address the rationale. Standing questions, follow-up limits and outcomes are unchanged.

### Schema approval

New tables are long-lived, shared, and expensive to change once data is in them, so a new table is never accepted by default. The engineer must have explicitly approved its design.

19. C6 identifies every table created by a migration in the change set.
20. For each new table, look for a recorded approval of the schema design: an `Approved schema` entry in `task-analysis.md` or a `speckit-progression` `step=speckit:schema-approval` comment on the ticket. Compare the approved design with the migration — table name, columns and types, nullability, keys, foreign keys and indexes.
21. Raise an **R-D6 needs-discussion** finding for any new table that has no recorded approval, or whose implementation departs from the approved design. Present the table's design as implemented — name, columns with types and nullability, primary key, foreign keys, indexes — and ask the engineer to approve it explicitly.
22. Only an explicit statement of approval of the presented design counts — *"I approve this schema"*, or an equivalent unambiguous statement. Silence, "looks fine", "go ahead", or "whatever you think" is not approval and is challenged per `rejection-patterns.md`. The agent never approves on the engineer's behalf.
23. An approved schema is recorded as `justified` with the engineer named as approver and the design summarised in the decision. If the engineer changes the design instead, the outcome is `changed` and C6 re-runs on the migration. An unapproved table after the follow-up limit is `unresolved` and carries the attention label like any other.

### Phase 3 — Summary

24. Write `implementation-review.md` beside `task-analysis.md` (normally `specs/<ticket-key>/`), per the output template. On a re-run the new file supersedes the old one.
25. Record a final `jira-worklog` entry (`step=summary`). Outcome `complete` where no finding is unresolved and every acceptance criterion is covered or has an accepted explanation; otherwise `open`.
26. Where any finding is unresolved or any criterion is uncovered, add the label `at-review-attention` (`labels.review_attention`). The summary comment's `Notes` begins with the line **"For code review: N unresolved observations — see below."** Leads find these with `labels = at-review-attention`.
27. Tell the engineer plainly that the review does not block their pull request, and that unresolved items will be visible to the reviewer.
28. On a re-run, earlier comments are left untouched. Where the re-run has no unresolved items, say in the summary that the earlier attention items are resolved. Never remove the label; the reviewer removes it at code review.

### General

29. Observe and question; never answer for the engineer. "Whatever you think" is declined and the question re-asked.
30. Do not modify code during the review unless the engineer explicitly asks for a specific change. Any such change produces outcome `changed` and a re-run of the relevant check.

## Developer Questions

- Documentation not run: *"I can't see up-to-date output from `<documentation skill>` for this branch. It tells me what's normal in this codebase, so without it I'm more likely to flag things that are house style. Would you like to run it first, or continue without it? If you continue, I'll note that on the ticket."*
- Uncommitted changes: *"There are uncommitted changes in `<files>`. Should I include them in the review?"*
- Coverage table: *"Here's how I've matched the acceptance criteria to tests. Is that right? Correct anything I've mis-matched, and point me at any existing tests I've missed."*
- Schema approval: *"This change adds the table `<table>`: `<columns with types and nullability>`, primary key `<pk>`, foreign keys `<fks>`, indexes `<indexes>`. I can't find an approval of this design `<or: this differs from the approved design in <differences>>`. Do you explicitly approve this schema as it stands, or would you like to change it?"*
- Finding: see `references/tone-guide.md`.

## Output Template

Written to `specs/<ticket-key>/implementation-review.md`.

```text
Generated: <date>
Skill: implementation-review
Skill-Version: <version>
Ticket: <ticket-key>
Engineer: <engineer identity>
Status: <complete | open>
Supersedes: <path and date of the prior run, or "none">

# Implementation Review — <ticket-key>

## Change Set

Branch: <branch>  Base: <base>
- <commit hash> <message> (<files counted> files)

Documentation skill: <run at <date> | not run — engineer chose to continue>

## Acceptance Criteria Coverage

| Criterion | Test(s) | Coverage |
|---|---|---|
| <criterion> | <test names> | <covered \| partially covered \| not covered> |

## Standing Questions

**SQ1.** <engineer's answer>
**SQ2.** <engineer's answer>

## Approved Schema

- **<table>** — approved by <engineer> on <date>. <one-line summary of the design>

## Findings

### <id> — <rule> — <outcome>

Location: <location>
Observation: <observation>
Reasoning: <engineer's reasoning in their words; approver where required>

## For Information

- <observation>

## Counts

justified <n> · changed <n> · withdrawn <n> · unresolved <n>
```

Omit any section with no content. Do not emit an empty heading.

## Acceptance Criteria

- The scenarios in `tests/scenarios.md` pass.
- The review never blocks the pull request, and the engineer is told so.
- Every finding ends in exactly one of `justified`, `changed`, `withdrawn`, `unresolved`, and each is recorded on the ticket with its rule ID.
- No finding exceeds the follow-up limit; persistence or seniority never makes a finding justified.
- No new table is recorded as approved without an explicit approval statement from the engineer against the presented design.
- `at-review-attention` is added when anything is unresolved or uncovered, and never removed by the skill.
- No finding text uses language from the tone guide's avoid list.
- No code is changed unless the engineer asks for a specific change.
- No repository file other than `specs/<ticket-key>/implementation-review.md` is written.

## Edge Cases

| Case | Behaviour |
|---|---|
checks C2–C13 only.
| No `task-analysis.md` | C12 is not applicable. Schema approval falls back to asking the engineer for every new table. |
| Branch has no commits beyond base | Report that there is nothing to review and stop. |
| Engineer asks the agent to fix a finding | Make only the specific change asked for, then re-run the check; outcome `changed`. |
