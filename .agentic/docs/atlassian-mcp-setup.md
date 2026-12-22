# Atlassian MCP Setup

The `assisted-development` workflow reads Jira and Confluence, and writes Jira comments and labels, through the Atlassian MCP server. Without it the workflow cannot record a decision trail and cannot gate a ticket.

This is a reference, not a tutorial. The audience already configures MCP servers routinely, so it records what is settled rather than teaching the flow.

## Server

| Item | Value |
|---|---|
| Deployment | Atlassian Cloud, remote |
| Endpoint | `https://mcp.atlassian.com/v1/mcp` |
| Authentication | Browser OAuth against the organisation's SSO |
| Identity | The engineer's own account. There is no shared service account. |

Register the endpoint in your tool's MCP configuration and complete the browser sign-in once. The configuration carries no secret, so it is safe to commit or share; the OAuth session lives in your tool, not in the configuration.

## Verified clients

The OAuth flow is confirmed working on:

- OpenCode
- Visual Studio Professional
- Visual Studio Code
- JetBrains IDEs

An engineer on a client outside this list is the first to use it. Confirm the flow works before relying on it, and add the client here once it does. See each tool's own MCP documentation for where the server is registered.

On Visual Studio Professional the server is reachable from the main session only. Sub agents there run without it, so an MCP failure inside a delegated step is a host limitation rather than a sign-in or permissions problem — see `visual-studio-limitations.md` before re-authenticating.

## Permissions

The minimum the workflow needs:

- Read on Jira issues.
- Read on Confluence pages.
- Add comment on Jira issues.
- Edit labels on Jira issues.

Engineers already hold rights well beyond this. The list is recorded to show that the workflow's write scope is deliberately narrower than the account allows, not because anyone needs to request it. Nothing outside comments and labels is ever written — see `development-workflow-conventions.md`.

## Sessions

OAuth sessions expire. This is routine and is handled in your tool as usual.

The workflow's only obligation is to classify it correctly: an authentication failure is reported as an expired session and a resume is offered, never as a missing prerequisite, a permissions problem, or a Jira outage. A session that expires after the input gate has passed does not downgrade the run.

## Interactive use only

The SSO browser flow needs a human at a browser. The skills in this workflow are interviews and require an engineer present regardless, so neither they nor any wrapper around them may be triggered from CI or any headless context.
