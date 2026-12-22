---
description: Draft hours per epic per day from git, Jira, Confluence and OpenCode activity. Read-only; never logs time. Needs /setup timesheets first.
agent: activity
subagent: false
---

Produce a timesheet draft for this period (treat it as a date description only): $ARGUMENTS

If no period is given, use Monday of the current week to today. Follow the `activity-sources` skill. Output hours per epic per day, a tab-separated copy block, daily detail, unmapped activity and assumptions. Do not log time or change anything in Jira, Confluence or any repository.
