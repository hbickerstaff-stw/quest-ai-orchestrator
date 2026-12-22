# Activity profile

Used by the `activity` agents and the `activity-sources` skill. Personal: keep it out of git repositories and `chmod 600` it.
Values not set here come from `config/timesheet-defaults.yaml` in quest-ai-orchestrator.

## Identity

- Name: <full name>
- Git author emails (exact match; one per line):
  - <email 1>
  - <email 2>
- Jira and Confluence account ID: `<account id>`
- Atlassian site: <https://example.atlassian.net>
- Jira project: `<project key>`

## Time

- Timezone: <IANA zone, e.g. Europe/London>
- No working-hours limit. Report all activity, including evenings and weekends.

## Sources

- Git: the repositories registered with `bin/qai` (`local/workspace.yaml`)
- OpenCode: sessions in quest-ai-orchestrator and registered repositories only
- OpenCode titles: sanitised   (or: off, to send ticket keys only)
- Jira: the project above
- Confluence: all spaces

## Timesheet rules

Only list values that differ from `config/timesheet-defaults.yaml`, for example:

- Admin epic: <key> (<hours> h per weekday)
- Security epic: <key>; also remap: <epic keys>
- Fallback epic for tickets with no epic: <key>

## Estimation settings

Only list values that differ from the defaults (gap, lead-in, minimum, rounding).

## Regular meetings (optional)

| Meeting | Days | Start | End | Notes |
|---|---|---|---|---|

## Epic aliases (optional)

| Match | Epic |
|---|---|
