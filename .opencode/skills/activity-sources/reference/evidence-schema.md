# Evidence schema

Every source returns evidence as JSON Lines: one JSON object per line, in a single fenced `jsonl` block. After the block, add a short note listing counts, failures and anything skipped.

| Field | Required | Meaning |
|---|---|---|
| `date` | yes | `YYYY-MM-DD`, in the effective timezone |
| `time` | yes | `HH:MM`, in the effective timezone, or `null` when only the date is known |
| `end` | no | `HH:MM` when the event is a span, such as a meeting |
| `source` | yes | `git`, `reflog`, `jira`, `confluence`, `opencode` or `meeting` |
| `kind` | yes | `commit`, `checkout`, `rebase`, `merge`, `reset`, `transition`, `comment`, `field-change`, `issue-created`, `page-edit`, `page-created`, `prompt`, `reply` or `meeting` |
| `ticket` | no | The `DIY-n` key the event refers to |
| `epic` | no | The `DIY-n` epic key, when known |
| `epic_summary` | no | The epic's summary, when known |
| `where` | yes | Repository name, Jira key, Confluence space and page title, or OpenCode directory |
| `summary` | yes | One line, at most 120 characters. No secrets, file contents or customer data |
| `ref` | yes | Commit hash, Jira or Confluence URL, or OpenCode session ID |
| `confidence` | yes | `high`, `medium` or `low` (below) |

## Confidence

- `high`: the user did this at this time. Their commit, their transition, their page version, their prompt.
- `medium`: the user was involved at this time, but the link to the ticket is inferred, for example a commit on a branch whose name has the key.
- `low`: involvement is indirect or the time is uncertain, for example a page they contributed to that someone else edited last.

## Example

```jsonl
{"date":"2026-12-17","time":"10:42","source":"git","kind":"commit","ticket":"DIY-10829","epic":null,"where":"fieldrep-glue","summary":"Upgrade symfony/psr-http-message-bridge","ref":"a1b2c3d","confidence":"high"}
{"date":"2026-12-17","time":"16:45","source":"jira","kind":"transition","ticket":"DIY-10859","epic":null,"where":"DIY-10859","summary":"Moved to Released","ref":"https://stagwellmc.atlassian.net/browse/DIY-10859","confidence":"high"}
```
