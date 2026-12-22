---
name: jira-worklog
description: Record the outcome of each completed step of an assisted-development skill as a comment on the Jira ticket, so the ticket carries a full decision trail and toolkit usage can be measured from Jira.
workflow: assisted-development
---

# Jira Worklog

Follow the shared conventions in `development-workflow-conventions.md`. This skill is the write path for the whole workflow, so the write scope and content safety rules there are binding on every call.

## Goal

Record the outcome of each completed step of any workflow skill on the Jira ticket, one comment per step, so that the ticket carries a full decision trail and toolkit usage can be measured from Jira.

Two things follow from that. Comments are never edited or deleted, because separate timestamped comments are what make time-in-step measurable. And a failed write never blocks the engineer, because a skill that stops an interview to report a Jira problem has inverted its own priorities.

**Requires the Atlassian MCP**, per `atlassian-mcp-setup.md`. The skill's entire function is writing to Jira; without it every call takes the pending-file path and nothing reaches the ticket. Where the skill is invoked directly and the MCP is absent, say so rather than silently accumulating pending entries.

## Inputs

Invoked by other skills rather than directly by an engineer, though direct invocation must work.

| Input | Required | Notes |
|---|---|---|
| `ticket_key` | Yes | For example `QDIY-1234` |
| `skill` | Yes | The calling skill, for example `task-analysis` |
| `skill_version` | Yes | From the calling skill's frontmatter or the workflow config |
`setup`, `draft`, `review`, `epic-gate`, `epic-aims`, `epic-context`, `epic-breakdown` |
| `outcome` | Yes | One value from the conventions outcome vocabulary |
| `mode` | Yes | `full` or `light` |
| `engineer` | Yes | The normalised identity, resolved once per run by the calling skill |
| `decisions` | No | Decision and rationale pairs; may be empty |
| `clarifications` | No | Approved clarifications with the named approver; may be empty |
| `open_items` | No | May be empty |
| `adr` | No | `{number, title, path, status, architect, review_date, review_format}`. Present only on calls from the `adr` skill. |
| `findings` | No | A list of `{id, rule, outcome, location, summary}`. Present only on calls from `implementation-review`. |
| `notes` | No | Free text, roughly 150 words maximum |

## Detection Logic

1. Validate the required inputs. A missing `ticket_key`, `skill`, `step`, `outcome`, `mode`, or `engineer` is a caller error — report it and write nothing. An unrecognised `outcome` is rejected rather than passed through, because the vocabulary is what makes the Jira metrics readable.
2. Determine whether this is the first write to the ticket in this run. If it is, add the label `agentic-toolkit` and the per-skill label `at-<skill>`. Labels are what make usage filterable with JQL; comment text alone is not reliably queryable. Do not re-add a label that is already present.
3. Compose exactly one comment using the template below and post it as a **new** comment. Never edit, never delete, never append to an existing one.
4. Before posting, scan the composed body for anything the content safety convention forbids: secrets, credentials, connection strings, tokens, personal data, or a code block longer than ten lines. Replace an over-long excerpt with a path or commit reference rather than truncating it silently.
5. Where an `adr` input is present, render the ADR section. Its first line is a machine-readable tag, in the same spirit as the header line: it exists so the ADR rate per application per quarter, the time from `Proposed` to `Accepted`, and the number of exceptions claimed can all be counted straight from Jira, without opening a repository. Omit any tag field whose value is not yet known rather than emitting an empty one.
6. Where a `findings` input is present, render the Findings section, one line per finding, each starting with a machine-readable tag. Counting outcomes per rule across tickets shows which rules are working: a rule almost always `justified` or `withdrawn` is a candidate for loosening or better detection; a rule often `changed` is catching real issues. The header line is unchanged, so existing callers are unaffected.
7. Drain the pending file.
8. On a comment write failure,
9. On a label write failure,
10. Return the comment ID on success,

Only comments and labels are written. No ticket field, status, or assignee, per the write scope convention — the account has permission to do so, and that is precisely why the boundary has to be observed deliberately.

## Developer Questions

This skill does not interview. It asks only where identity cannot be resolved without help, and only once per run.

- Where the MCP's authenticated user cannot be resolved and git `user.email` is being used instead: *"I couldn't resolve your Atlassian user from the MCP, so I'm about to record this run against `<git email>`. Is that the right identity for you on this ticket? If you've worked on it under a different account, tell me now — otherwise the same person shows up twice in the history."*

- Where neither source resolves: *"I need an identity to record this run against. What should I use? It needs to match how you appear in Jira, so that the trail on this ticket reads as one person."*

- Where the skill is invoked directly and the Atlassian MCP is not available: *"The Atlassian MCP isn't available, so nothing I record will reach the ticket — it will queue in `.agentic-toolkit/pending-worklog.md` instead. Do you want me to queue this entry, or stop here so you can sign in first?"*

## Output Template

One comment per call. The header line is machine-readable and must match this form exactly, on a single line, as the first line of the comment.

```text
[agentic-toolkit] skill=<skill> version=<skill_version> step=<step> outcome=<outcome> mode=<mode> engineer=<engineer>

**<Skill name> — <step>**

Decisions
- <decision> — <rationale>

Clarifications
- <clarification> (approved by <name>)

Open items
- <item> — <what is needed to close it, and who from>

ADR
- [adr=<number> status=<status> architect=<name> app=<application>] <path>
- <one-line summary of the decision, or of the review outcome>

Findings
- [finding=<id> rule=<rule> outcome=<outcome>] <location> — <summary>

Notes
<optional free text>
```

Omit a section entirely when its list is empty. Do not emit an empty heading.

The pending file, written only on failure:

```text
## <timestamp> — <ticket_key> — pending-comment
Reason: <failure reason>

<the full comment body, verbatim, including its header line>

## <timestamp> — <ticket_key> — pending-label
Reason: <failure reason>
Labels: <label>, <label>
```

## Acceptance Criteria

- Each call produces exactly one new comment whose first line is a valid header line.
- No existing comment is ever edited or deleted.
- Labels are added once per ticket and are not duplicated on subsequent calls.
- A simulated comment-write failure produces a pending-file entry, a clear message to the engineer, and no interruption to the calling skill.
- A pending entry is retried and removed on the next successful call.
- A label failure does not prevent the comment from being written.
- No ticket field, status, or assignee is modified by any call.
- No secret, credential, token, or personal data appears in any comment or in the pending file.
- No code block in a comment exceeds ten lines.
- A call carrying an `adr` input produces an ADR section whose first line is a parseable tag, and a call without one produces no ADR section.
- A call carrying a `findings` input produces one parseable tagged line per finding, for example `- [finding=F3 rule=R-L1 outcome=unresolved] src/Orders/OrderRepository.cs:42–68 — discount rules applied in repository`; a call without one produces no Findings section.
- One engineer never appears under two identities across a single ticket's history.

## Edge Cases

| Case | Behaviour |
|---|---|
| Atlassian MCP absent entirely | Say so. On direct invocation, ask before queueing rather than silently accumulating pending entries. |
| OAuth session expired mid-run | Report it as an expired session and offer to resume. Never report it as a missing prerequisite, a permissions problem, or a Jira outage — misclassification sends a capable engineer to diagnose the wrong thing. |
| Ticket key does not exist, or is not readable | Report it to the caller and write nothing. Do not create a pending entry for a ticket that cannot receive it. |
| Comment exceeds Jira's size limit | Trim `notes` first, then the least significant section. Never trim decisions, clarifications, or open items — they are the record. |
| Pending file exists from a previous run | Drain it before the current entry, oldest first. |
| Called twice for the same step | Both comments are written. Duplicate suppression would require editing history, which this skill does not do. The timestamps distinguish them. |
| Unrecognised `outcome` value | Reject the call. A vocabulary that silently accepts new values stops being a vocabulary. |

## Frequency

Every completed step of every skill in the workflow. Not scheduled, not batched, and not deferred to the end of a run — a run abandoned halfway must still have recorded the steps that completed.
