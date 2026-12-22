---
name: change-summary
description: Run after documentation-update and before implementation-review on every ticket in the assisted-development workflow. Writes a concise, human-oriented summary of the ticket and re-condenses the summary of its parent epic, so a developer can read the epic summary first, drill into ticket summaries for detail, and open Spec Kit artifacts only when essential.
workflow: assisted-development
---

# Change Summary

Follow the shared conventions in `development-workflow-conventions.md` for the engineer as arbiter, identity, outcomes and Jira recording, **and** `documentation-workflow-conventions.md` for output root resolution, front matter, confirmed paraphrase and index maintenance. Neither is restated below.

## Goal

Give people a short, readable route into a change, without removing any detail agents rely on.

The documentation is read in three layers, each shorter than the one below it:

1. **Epic summary**: what the epic delivered and why, across all its tickets. Read first.
2. **Ticket summary**: what one ticket changed, its impact and its key decisions. Read for detail.
3. **Detailed record**: the application documentation set, ADRs, `task-analysis.md` and Spec Kit artifacts. Read only when essential.

This skill writes layers 1 and 2. It never restates layer 3; it links to it. A summary that repeats the detail has failed at its one job.

## Inputs

- The ticket key, mode and normalised engineer identity from earlier skills in the session.
- The parent epic key, from the ticket through the Atlassian MCP. Where the ticket has no epic, only the ticket summary is written.
- `specs/<ticket-key>/task-analysis.md`, any ADRs written for the ticket, and the `step=documentation` decisions from `documentation-update`.
- The change set, as `documentation-update` defines it.
- `specs/<epic-key>/epic-context.md` where present, for the epic's aims.
- Existing ticket summaries for the epic, for the condensation.

## Detection Logic

1. **Prerequisite.** Confirm `documentation-update` has run for the ticket: a `step=documentation` comment exists. Where it has not, ask the engineer to run it first. The summary links to the documents it updated, so it cannot be written before them.
2. **Draft the ticket summary** using the template below, within `limits.ticket_summary_max_lines`. Draw every statement from the inputs; add no new facts. The `Summary` section is written for someone who has not read the code: no file paths, class names, task IDs or Spec Kit terminology. Omit `Operational Notes` where nothing applies, rather than filling it in.
3. **Confirm.** Present the draft and ask the engineer whether it describes the change accurately and plainly. Apply corrections as confirmed paraphrase.
4. **Write** `<docs>/changes/<epic-key>/<ticket-key>.md`, or `<docs>/changes/<ticket-key>.md` where there is no epic.
5. **Condense the epic summary.** Re-read every ticket summary in `<docs>/changes/<epic-key>/` and rewrite `<docs>/changes/<epic-key>/README.md` within `limits.epic_summary_max_lines`. Rewrite it from the ticket summaries each time; never append to it. It describes the epic's outcome as it now stands, not a log of tickets. Each ticket appears once in the `Tickets` table with a one-line description.
6. **Confirm** the epic summary with the engineer, as in step 3.
7. **Index.** Add `changes/` to `index.md` once, as the recommended starting point for anyone reading about recent change.
8. **Record** via `jira-worklog` (`step=change-summary`, `outcome=pass`), with the ticket summary's `Summary` and `Impact` sections as the comment body, so the ticket carries the human version.
9. Hand over to `implementation-review`.

## Developer Questions

- Draft: *"Here's the summary of `<ticket-key>` for someone who hasn't seen the code: `<draft>`. Is it accurate, and is anything in it too detailed?"*
- Epic: *"With `<ticket-key>` included, the epic summary now reads: `<draft>`. Does that still describe what the epic is delivering?"*
- Over the limit: *"The draft is `<n>` lines against a limit of `<limit>`. I suggest dropping `<section or point>`, which is already covered in `<linked document>`. Agreed?"*

## Output Template

Ticket summary, `<docs>/changes/<epic-key>/<ticket-key>.md`:

```text
<front matter per documentation-workflow-conventions.md>

# <ticket-key> — <ticket title>

Epic: [<epic-key>](README.md)

## Summary

<3–5 plain sentences: what changed and why.>

## Impact

- <who or what is affected: users, APIs, data, other services>

## Key Decisions

- <one line each, linking to the ADR or task-analysis.md>

## Operational Notes

- <configuration, migrations, deployment order, rollback; omit the section if none>

## Further Detail

- <links to the updated documentation set pages>
- Spec Kit artifacts: `<feature-directory>/`
```

Epic summary, `<docs>/changes/<epic-key>/README.md`:

```text
<front matter per documentation-workflow-conventions.md>

# <epic-key> — <epic title>

## Outcome

<5–8 plain sentences: what the epic delivers and why, as it stands now.>

## Impact

- <the combined effect across tickets>

## Key Decisions

- <the decisions that shape the epic, linking to ADRs>

## Tickets

| Ticket | Change |
|---|---|
| [<ticket-key>](<ticket-key>.md) | <one line> |
```

## Configuration

```yaml
limits:
  ticket_summary_max_lines: 40
  epic_summary_max_lines: 60
```

## Acceptance Criteria

- Each ticket summary and epic summary is within its line limit, front matter excluded.
- No `Summary` or `Outcome` section contains a file path, class name, task ID or Spec Kit term.
- Every statement traces to `task-analysis.md`, an ADR, the documentation update, the change set or a confirmed engineer answer.
- The epic summary lists every ticket summary in its folder exactly once and is rewritten, not appended to.
- The run produces exactly one `step=change-summary` worklog comment.

## Edge Cases

| Case | Behaviour |
|---|---|
| Ticket has no epic | Write `<docs>/changes/<ticket-key>.md` only; skip steps 5–6. |
| Re-run on the same ticket | Rewrite the ticket summary in place, then re-condense the epic summary. |
| Ticket moved to another epic | Move the ticket summary to the new epic's folder and re-condense both epic summaries. |
| `documentation-update` recorded no change | Still write the ticket summary; `Further Detail` links to `task-analysis.md` only. |
| Epic summary over the limit | Condense harder: merge related points and shorten ticket lines. Never drop a ticket from the table. |
