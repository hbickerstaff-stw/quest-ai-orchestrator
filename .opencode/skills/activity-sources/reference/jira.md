# Jira source

Call the Atlassian MCP tools directly (Code Mode is turned off for the activity agents). Only these read tools are allowed: `jira_search`, `jira_get_issue`, `jira_batch_get_changelogs`, `jira_get_issue_dates`. Every other Atlassian tool is denied.

Account ID: read it from the Identity section of the profile (`ACCOUNT_ID` below).

## 1. Find issues the user touched

```text
project = DIY AND issuekey in updatedBy("ACCOUNT_ID", "SINCE", "UNTIL_PLUS_ONE")
```

- `updatedBy()` needs the account ID. `currentUser()` is rejected inside it on this site.
- Use `fields: "summary,issuetype,parent,status,created"` and `limit: 50`. Page with `start_at` or the returned page token until no more results.
- Also run `project = DIY AND reporter = currentUser() AND created >= "SINCE" AND created < "UNTIL_PLUS_ONE"` with the same fields, for issues created in the period.

## 2. Collect the user's own actions

- `jira_batch_get_changelogs` with up to 20 keys per call. Keep only history entries whose author is the user and whose time is in the period. Discard all other entries.
  - A `status` change becomes `kind: transition` ("Moved to <status>").
  - Other fields become `kind: field-change` ("Changed <field name>"; don't copy old or new values).
- Comments: `jira_get_issue` with `fields: "summary,issuetype,parent"`, `comment_limit: 100` and **`update_history: false`**. Keep only comments authored by the user in the period, as `kind: comment` with summary "Commented". Discard every other comment immediately; never quote, summarise or mention other people's comments or names.
- Issues created by the user in the period become `kind: issue-created`.

Worklogs are not collected, because the worklog tool returns every user's entries.

Convert times to the effective timezone (profile, else `config/timesheet-defaults.yaml`). All of these are `confidence: high`.

## 3. Resolve epics

For every ticket key in your results, and every key the coordinator sends you:

1. Read `parent` and `issuetype`.
2. If the issue is an Epic, it is its own epic.
3. Otherwise fetch the parent with `jira_get_issue`, `fields: "summary,issuetype,parent"`, `comment_limit: 0` and `update_history: false`, and repeat, up to 4 levels. In DIY, a Sub-task's parent is usually a Task or Story, whose parent is the Epic, for example `DIY-10799` to `DIY-10554` to `DIY-8071`.
4. If no epic is found, set `epic: null` and say why.

Cache results so each issue is fetched once. Return an epic map (`ticket -> epic key and summary`) after the evidence block.
