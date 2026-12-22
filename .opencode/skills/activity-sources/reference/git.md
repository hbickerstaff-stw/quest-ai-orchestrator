# Git source

Run:

```bash
.opencode/skills/activity-sources/scripts/git-activity.sh SINCE UNTIL
```

`SINCE` and `UNTIL` are inclusive `YYYY-MM-DD` dates. The script takes exactly these two arguments. It searches only the repositories this engineer registered with `bin/qai` (`local/workspace.yaml`: `quest-ai-speckit` plus each service path), and lists only commits authored with the email addresses in the Identity section of the engineer's profile. Nothing personal is hard-coded in the script.

It prints a TSV with a header:

| Column | Meaning |
|---|---|
| `source` | `commit` (authored by the user, any branch; stashes excluded) or `reflog` (local HEAD movement in this clone) |
| `datetime` | ISO 8601 with offset, in your timezone. Commits use the author date |
| `repo` | Catalog service name, or `quest-ai-speckit` |
| `ref` | For commits, the ref it was reached from (`refs/heads/...` or `refs/remotes/...`). For reflog, `HEAD` |
| `id` | Short hash |
| `tickets` | `DIY-n` keys found in the ref or message, upper-cased |
| `summary` | Commit subject or reflog message |

## Converting to evidence

- `commit` rows become `source: git`, `kind: commit`. Confidence `high` when the key is in the message; `medium` when it only comes from the branch name; `medium` with no ticket.
- `reflog` rows become `source: reflog`. Map the message prefix to `kind`: `checkout:` to `checkout`, `commit` to `commit`, `rebase` to `rebase`, `merge` or `pull` to `merge`, `reset` to `reset`. For a checkout, take the ticket from the target branch (`moving from X to Y`, use `Y`). Confidence `medium`.
- Reflog only covers clones on this machine, and every entry in it is the user's own action. It includes work that never became a commit.
- Drop reflog `commit` entries whose hash also appears as a `commit` row.
- Rebases and amends rewrite commits, so a commit date can differ from when the work happened. Mention this when a day's evidence is mostly rebase-related.
- Branch names can contain other people's names (for example `jsmith/...`). Keep the ticket key, but don't repeat personal names in summaries.

If the script fails for one repository it continues with the others. Report any error output.
