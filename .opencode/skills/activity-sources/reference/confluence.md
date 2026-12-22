# Confluence source

Call the Atlassian MCP tools directly (Code Mode is turned off for the activity agents). Only these read tools are allowed: `confluence_search` and `confluence_get_page_history`. Every other Atlassian tool is denied.

## 1. Find pages

Run both CQL queries with `limit: 50`, paging until done:

```text
type = page AND contributor = currentUser() AND lastModified >= "SINCE" AND lastModified < "UNTIL_PLUS_ONE"
type = page AND creator = currentUser() AND created >= "SINCE" AND created < "UNTIL_PLUS_ONE"
```

`contributor` means the user edited the page at some point, not necessarily in the period.

## 2. Decide whether the user edited it in the period

- If `version_author` is the user and `version_date` is in the period: `kind: page-edit`, time from `version_date`, `confidence: high`.
- Otherwise, check up to 5 earlier versions with `confluence_get_page_history` (version numbers below the current one). Use only each version's author and date. Record each version the user authored in the period as a `page-edit`, `confidence: high`. Ignore the page body.
- If history can't confirm it: one `page-edit` with `time: null`, `confidence: low`, and say so.
- Pages created in the period: `kind: page-created`, `confidence: high`.

Convert times to the effective timezone (profile, else `config/timesheet-defaults.yaml`).

## 3. Link to tickets

- Use `DIY-n` keys in the page title, or in the search excerpt.
- Otherwise leave `ticket: null` and put the space and title in `where`, so the coordinator can apply epic aliases or list it as unmapped.

Don't copy page content into evidence, and don't name other editors. The summary is the page title and "edited" or "created".
