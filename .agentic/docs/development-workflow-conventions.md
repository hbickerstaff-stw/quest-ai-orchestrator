# Development Workflow Conventions

Cross-cutting rules for every skill in the `assisted-development` workflow and its three sub-workflows — `feature-development`, `structural-refactor` and `re-engineering` — and in `epic-initiation`. They are written once here and linked from each skill. A `SKILL.md` in these workflows must not restate them.

## The engineer is the arbiter

The agent observes, challenges, drafts and records. It does not decide.

Where an engineer attempts to delegate a decision back to the agent — "whatever you think", "you decide" — the agent declines, offers what it can observe from the code or the ticket, and re-asks. An answer the agent supplied is not evidence that the engineer has thought about the problem, which is the only thing these skills exist to produce.

## Recording answers — confirmed paraphrase

Answers are recorded as **confirmed paraphrase** by default, in the workflow's own voice, with context the engineer left implicit made explicit. Every paraphrase is played back before it is recorded:

> "I've recorded this as: `<paraphrase>`. Is that right, or have I misread it?"

An unconfirmed paraphrase is never recorded as final. It carries `STATUS: awaiting engineer confirmation`.

Verbatim quotation is reserved for where the exact words matter: a justification for a flagged risk, a position that disputes an agent finding, or a statement of risk or commitment a later reader may be held to.

**Never make an answer stronger than it was.** Neither a paraphrase nor a cleaned-up summary may remove a hedge the engineer meant. If they said they were not certain, the record says so.

## Ambiguity, and the difference between a hedge and an honest gap

These are not the same thing and must not be handled the same way.

A **hedge** is an answer presented as an answer while committing to nothing: "should be fine", "the usual approach", "not much data". It is challenged. Quote the vague part, say why it is not sufficient, and ask a narrower follow-up. Two follow-ups maximum, after which the question is marked `open`.

An **honest "I don't know"** is a valid answer. It is never challenged. Confirm what specifically is unknown, classify it as a gap, and route it. An engineer who says they do not know has given usable information; an engineer who hedges has not.

## Outcome vocabulary

One vocabulary across the workflow, so Jira metrics are unambiguous. Every run ends in exactly one terminal state.

| Outcome | Meaning | Terminal |
|---|---|---|
| `pass` | A check or phase completed with nothing outstanding | No |
| `gaps-found` | A phase completed and identified gaps needing routing | No |
| `resolved` | Routed gaps were closed within the session with named approval | No |
| `skipped` | A domain was skipped with a stated, accepted reason | No |
| `complete` | The run finished; the ticket is **ready** to start | Yes |
| `blocked` | The run stopped; the ticket is **not ready**. One or more gaps are unresolved, or one or more questions remain open | Yes |

Six further outcomes belong to the `adr` skill. They are listed separately because they describe the progress of a decision record rather than the readiness of a ticket, and mixing the two would make the Jira metrics ambiguous.

| Outcome | Meaning | Terminal |
|---|---|---|
| `required` | The significance test matched a category and failed the reversal test; an ADR is needed | No |
| `not-required` | No ADR is needed, or an architect judged that none is needed | Yes |
| `approved` | A senior architect reviewed the ADR and accepted it; implementation may start | Yes |
| `changes-requested` | A reviewing architect asked for changes; the ADR stays `Proposed` | No |
| `rejected` | A reviewing architect rejected the decision; the task analysis needs revisiting | Yes |
| `exception` | The review was skipped under the senior-architect-on-a-new-application exception | Yes |

Five further outcomes belong to the `implementation-review` skill. They describe the discussion of a finding in a finished change, not the readiness of a ticket, and the review never blocks.

| Outcome | Meaning | Terminal |
|---|---|---|
| `justified` | The engineer's reasoning for a finding holds; recorded with the approver where the rule needs one | No |
| `changed` | The engineer changed the code in response to a finding, and the check was re-run | No |
| `withdrawn` | The finding was a false positive, agreed by the agent | No |
| `unresolved` | After the follow-up limit, the reasoning did not address the concern; visible to code review | No |
| `open` | The review finished with at least one unresolved finding or uncovered acceptance criterion; the ticket carries `at-review-attention` | Yes |

The review's clean terminal state is `complete`, meaning no finding is unresolved and every criterion is covered or explained. It does not gate the pull request.

`blocked` is the single not-ready terminal state for `task-analysis`.

`exception` is deliberately its own outcome rather than a variety of `approved`, so that exceptions can be counted. An exception that were indistinguishable from an approval would be invisible exactly where it most needs to be visible.

## Generated file front matter

Every file this workflow generates begins with:

```
Generated: <date>
Skill: <skill-id>
Skill-Version: <version>
Ticket: <ticket-key>
Engineer: <engineer identity>
Status: <ready | not ready | ready (ungated)>
```

## Asking a question — self-contained context

Every question put to the engineer must be answerable from that one message, without scrolling back or opening a file. The engineer may have been away, the conversation may be long, and earlier messages may have scrolled out of view.

Each question message contains, in this order:

1. **Where we are** — the skill, the phase or domain, and progress, for example *"task-analysis · D4 Integration · question 3 of 6"*.
2. **What this is about** — the subject in one or two sentences: the ticket, criterion, finding, file or experiment the question concerns. Quote the relevant text directly, and give file paths with line ranges, rather than referring to "the criterion above" or "as discussed".
3. **Why it is being asked** — one sentence on the risk or decision the answer settles.
4. **What has already been established** — only where it bears on this question: prior confirmed answers, inherited epic answers, or what the agent observed in the code. Keep it to the few facts the question depends on.
5. **The question** — a single question, set apart on its own line, with the options listed where it is structured.
6. **A good answer includes** — where the skill defines one, so the engineer knows the expected shape before answering.

Follow-ups restate the subject and quote the part of the previous answer that was not sufficient; they never say only "can you be more specific?". Never ask two questions in one message, and never rely on the engineer remembering an earlier message, file or tool output.

Keep it short. Context is there to make the question answerable on its own, not to replay the conversation: two to six lines before the question is normal.

## Write scope

Skills in this workflow write: their own output file, Jira comments, and Jira labels. Nothing else. No ticket field, no status, no assignee, no repository file.

**One deliberate exception.** The `adr` skill writes architecture decision records into the repository's ADR folder, and creates that folder and its README on first use. This is an extension of scope decided here rather than a capability the skill picked up incidentally, and it is drawn as narrowly as the purpose allows: the ADR folder only, never code, never the documentation workflow's output, never `task-analysis.md`. An ADR is a repository artifact by nature — it lives beside the code it governs and is committed on the branch that implements it — so there is nowhere else for it to go. Accepted and rejected ADRs are then immutable, with one exception of their own: the status line of an ADR being superseded.

**This restraint is otherwise self-imposed and unenforced.** Engineers hold full create, update and manipulate rights on tickets, and the MCP acts as the engineer, so nothing outside these conventions prevents a skill from rewriting an acceptance criterion, transitioning a ticket, or reassigning it. The boundary holds only because the skills observe it.

That matters more than it would if the permission model enforced it:

- **A skill that edits a ticket destroys the audit trail it exists to create.** The value of the worklog is that the ticket shows what a human decided. A ticket the agent has also been editing cannot demonstrate that.
- **An agent-written acceptance criterion is not a product decision**, however well drafted. Approved clarifications are recorded as comments for a human to apply.
- **The failure is silent.** An over-reaching write succeeds, looks helpful, and is only discovered later when someone asks who changed a criterion.

Any future extension of this scope is a deliberate decision recorded here, never an incidental capability picked up because the permission happened to be available.

**`implementation-review`.** It may change code only when the engineer explicitly asks for a specific change during the review, and the finding is then recorded as `changed`. It adds the `at-review-attention` label but never removes it; the reviewer removes it at code review.

The skill may create Jira epics and tasks, and dependency links between issues it created, and nothing else:
- only those whose summaries, detailed descriptions and links the lead has just confirmed, as shown;
- each ticket only after the lead has reviewed and explicitly agreed its acceptance criteria immediately before that ticket is created, one ticket at a time, never as a batch;
- each created once, with its key or link recorded in the plan before the next is created;
- links only between issues whose keys the plan records, with the prerequisite as the blocking issue;
- acceptance criteria only where the lead has confirmed them, each drafted from a cited specification passage or marked as supplied by the lead, never invented;
- never editing, transitioning, assigning, unlinking or deleting any issue afterwards, including one it created.

After creation, the human-authored record is the confirmed plan, and the ticket is owned by `epic-initiation` and `assisted-development` under the normal scope.

**`characterization-capture`.** Characterization tests

## Engineer identity

Resolved once per run by the entry skill and passed unchanged to every later call. Resolution order:

1. The MCP's authenticated user.
2. Git `user.email`.
3. Ask the engineer.

Where a fallback is used, confirm it with the engineer before the first write. One human must never appear under two identities across a ticket's history, or the usage metrics the worklog exists to produce are worthless.

## Content safety

No secret, credential, connection string, token, or personal data appears in any comment or generated file. Code excerpts are limited to ten lines; reference anything longer by path or commit hash.

## The Atlas extension point

Questions marked `atlas_answerable` identify cross-service questions that Project Atlas will later be able to pre-fill or verify from the service dependency graph. **The field is inert and has no behaviour attached to it.**

When Atlas is available, the intended change is narrow: for a question so marked, the skill queries Atlas, presents what the graph shows, and asks the engineer to confirm or correct it. The question text, the requirement for a structured answer, and the engineer's ownership of the answer all stay exactly as they are.

Until then, every answer comes from the engineer. Cross-service questions still demand structured answers — named services, endpoints, events, tables — so that integration is later a swap rather than a redesign. Add no Atlas code, configuration or dependency.

## Read-only against the repository

These skills read the codebase to challenge answers. They must not edit, create, or stage any file other than their own output. Implementation is not their job, and the temptation to start it is refused explicitly.

The `adr` skill's ADR folder is its own output under this rule, per the exception in the write scope section. It still does not commit or stage: the engineer commits the ADR on their branch.

The `characterization-capture` skill's new test files are likewise its own output under this rule, per the write scope exception.

## Agent, skill and workflow definitions are immutable during a run

No skill, workflow step, orchestrator or sub agent may create, edit, rename, or delete any file under `.agentic/agents/`, `.agentic/skills/`, `.agentic/workflows/`, `.agentic/context/`, `.agentic/docs/`, `.github/agents/`, or `.github/skills/` — even when a definition looks wrong, out of date, or in conflict with the task. This has no exception, including `implementation-review` when the engineer asks for a change and `documentation-update` when documenting the repository.

Where a definition appears defective, stop, tell the engineer which file and why, and record it as an open item. The fix is made in the source toolkit repository and redeployed with `agentic-init`; it is never made in place.

The rule is enforced by a deterministic, non-agentic check rather than by agent judgement. `agentic-init` installs `.agentic/bin/verify-definitions.py` (standard-library Python) and records a SHA-256 hash of every installed definition, plus the skills each workflow declares, in `.agentic/integrity-manifest.json`. Before every stage a workflow runs `python .agentic/bin/verify-definitions.py --workflow <name> --stage <stage>`. The script also compares the manifest with the committed copy, so editing a skill and its hash together is still detected. Exit `0` means proceed; anything else means stop, show the output verbatim, and neither continue nor repair. The agent does not interpret, override or skip the result.
