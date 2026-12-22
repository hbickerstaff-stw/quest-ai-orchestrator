# OpenCode source

Run from the quest-ai-orchestrator root:

```bash
.opencode/skills/activity-sources/scripts/oc-activity.sh SINCE UNTIL
```

It reads root sessions from the local OpenCode service with `opencode api get`. The script itself limits what you receive:

- Only sessions whose directory is quest-ai-orchestrator, `quest-ai-speckit` or a repository registered in `local/workspace.yaml`. Sessions in any other directory are excluded before their messages are fetched; a count of excluded sessions goes to stderr.
- Timesheet runs (agent `activity`) are already dropped.
- No absolute paths, and never message content.
- Titles are sanitised (emails, URLs, UUIDs and long numbers redacted, truncated to 60 characters), or empty when the profile says `OpenCode titles: off`.

One row per user prompt and per completed assistant reply in the period. TSV columns: `source`, `datetime` (your timezone), `where` (reference alias, such as `questions`), `session`, `agent`, `kind` (`user` or `assistant`), `tickets` (`DIY-n` keys from the title or a `specs/DIY-n-...` folder), `title`.

## Converting to evidence

- `user` rows become `kind: prompt`; `assistant` rows become `kind: reply`. Both use `source: opencode`, `where` = the alias, and `ref` = the session ID.
- Ticket key, in order:
  1. the `tickets` column;
  2. the branch checked out in that repository at that time, from git reflog evidence;
  3. otherwise `null`.
- Confidence: `high` with a key from the title, `medium` from a folder or branch, `low` with no key.
- Summary: the sanitised title, or "OpenCode session in `<alias>`" when titles are off.

Subagent sessions are excluded, because their activity is already covered by the parent session's replies. If a long session looks cut off, say so.
