# Visual Studio Professional Limitations

Visual Studio Professional's Copilot agent runs sub agents in an isolated context that does **not** carry the MCP server connections of the main session. A sub agent launched there cannot reach the Atlassian MCP, or any other MCP server, and will report the tooling as missing rather than as unavailable.

This is a host limitation, not a configuration fault. Nothing in `.agentic/` can work around it, and registering the server again inside the sub agent does not help.

## What this means in practice

- **Do not fan out to sub agents** for any step that needs an MCP server. Delegation is safe only for work that stays entirely within the filesystem and the model.
- **Every MCP call must happen in the main context.** Read the ticket, write the comment, apply the label, fetch the Confluence page — all of it in the session the engineer is actually sitting in.
- **Treat a sub agent MCP failure as this limitation first.** It is not an expired OAuth session and not a permissions problem, so do not send the engineer to `atlassian-mcp-setup.md` to re-authenticate over it.

## Announce it at session start

When the target was initialised with `--visual-studio`, state the limitation once at the start of the session, before any plan or delegation is proposed. Two lines is enough:

> Visual Studio Professional sub agents cannot access MCP servers. I will keep all MCP calls in this main context and will not fan out to sub agents for them.

Say it up front rather than at the point of failure. An engineer who learns this after a delegated step has already failed has lost the run, and the failure looks like a broken Atlassian setup when it is not.

## Affected workflows

`adr`, `speckit-handover`, and `speckit-progression` — all
