# OpenCode source

Run:

```bash
.opencode/skills/activity-sources/scripts/oc-activity.sh SINCE UNTIL
```

It reads root sessions from the local OpenCode service with `opencode api get` and prints one row per user prompt and per completed assistant reply in the period. TSV columns: `source`, `datetime` (your timezone), `directory`, `session`, `agent`, `kind` (`user` or `assistant`), `title`.

## Converting to evidence

- `user` rows become `kind: prompt`; `assistant` rows become `kind: reply`. Both use `source: opencode` and `ref` = the session ID.
- Skip sessions whose `agent` is `activity`. Those are timesheet runs.
- Ticket key, in order:
  1. a `DIY-n` key in the session title;
  2. a `specs/DIY-n-...` folder in the directory;
  3. the branch checked out in that directory's repository at that time, from git reflog evidence;
  4. otherwise `null`.
- Confidence: `high` with a key from the title, `medium` from directory or branch, `low` with no key.
- `where` is the directory relative to your home directory, or the reference alias when the directory is a registered repository.
- Use the session title as the summary, shortened to one line.

Subagent sessions are excluded, because their activity is already covered by the parent session's replies. Message lists are assumed to be complete per session; if a long session looks cut off, say so.
