# Using OpenCode with this repository

Start OpenCode from the **root** of this repository. Skill sources in `opencode.jsonc` are relative paths that resolve from the working directory, so starting from a subdirectory such as `specs/` silently drops every team skill. Agents and references still load in that case, which makes the problem easy to miss.

The configuration here gives every session:

- The six Survey DIY service repositories as **references**, so the agent knows where each one lives.
- The team **skills** from `.agentic/skills/` and `.github/skills/` (Spec Kit).
- The team **agents** from `.agentic/agents/`. `orchestration-expert` is the default primary agent; the others are subagents.
- **Commands** for common entry points.
- **Routing instructions** that tell the agent to use `catalog/` to decide where a change belongs.

OpenCode also loads `AGENTS.md` automatically. It does not read `CLAUDE.md`.

For scoping features and maintaining the catalog, see [How to scope a feature](how-to-scope-a-feature.md).

## Files

| File | Purpose |
| --- | --- |
| `opencode.jsonc` | Default agent, references, skill sources, permissions and agent registrations |
| `.opencode/instructions/cross-repo-routing.md` | How the agent uses the catalog to route changes, safety rules, and the `python3` fallback for the integrity gate |
| `.opencode/commands/scope.md` | `/scope <change>`: runs in the current session. Finds affected services and proposes `specs/<feature>/scope.yaml`, asking before it writes |
| `.opencode/commands/impact.md` | `/impact <service> [focus]`: runs in the built-in read-only `explore` subagent. Reports dependency and contract impact |
| `.opencode/commands/review-service.md` | `/review-service <service> [focus]`: runs in the `code-reviewer` subagent. Read-only review of a service repo's uncommitted changes |

`/review-service` is named this way so it doesn't replace OpenCode's built-in `/review`, which reviews commits, branches or PRs in the current repository.

`/scope` drafts `scope.yaml` by hand. It is an alternative to `agentic-init scope init`; either way, run `scope show --strict` afterwards to check it.

## Agents

Each agent's system prompt is loaded from its `.agentic/agents/<name>.md` file, so `agentic-init` stays the single source of truth. Only OpenCode-specific settings live in `opencode.jsonc`: the mode, a short description and permissions.

- `orchestration-expert` is the default agent for new sessions, matching `AGENTS.md`. Switch to `build` for quick, single-repo edits.
- `code-reviewer`, `security-reviewer` and `privacy-reviewer` are read-only. They can read, search, load skills, search the web and run read-only git commands. They cannot edit files, launch other agents, use MCP tools or run other shell commands. Web fetches ask first. `security-reviewer` may run `npm audit` and asks before running other scanners; `privacy-reviewer` asks before running `semgrep`.
- All other agents are subagents and follow the global permission rules below.

Things to know:

- A non-empty system prompt replaces OpenCode's base prompt for that agent. Project instructions, skills and references are still added.
- If an `.agentic/agents/<name>.md` file is renamed or removed, `{file:...}` resolves to an empty string with no error, and the agent falls back to a generic prompt. Keep the `agents` entries in `opencode.jsonc` in step with `.agentic/agents/`.
- The `skills:` list in `.agentic/agents/*.md` frontmatter is not an OpenCode field. The agent reads it as part of its prompt and loads those skills with the `skill` tool.

## Service repositories

Reference aliases match the service names in `catalog/services/*.yaml`. Paths are relative to this repository:

| Alias | Path |
| --- | --- |
| `questions` | `../eib/managed-overrides/questions` |
| `survey-builder-glue-app` | `../eib/managed-overrides/survey-builder-glue-app` |
| `fieldrep-glue` | `../eib/managed-overrides/fieldrep-glue` |
| `survey-builder-spa` | `../spa/survey-builder-spa` |
| `field-reporting-responses-spa` | `../spa/field-reporting-responses-spa` |
| `participation-spa` | `../spa/participation-spa` |

The same names are used in three places: the catalog `name`, the `opencode.jsonc` reference alias, and the key in `.agentic/local/workspace.yaml`. To add a service:

1. Seed its catalog entry with `agentic-init scope seed` (see the scoping guide).
2. Add a reference with the same alias in `opencode.jsonc`.
3. Add an `external_directory` allow rule for its path, both in the global `permissions` and in each reviewer agent.

These paths assume the standard checkout layout under `~/code/`. `.agentic/local/workspace.yaml` remains the source of local paths for `agentic-init scope` commands. If your layout differs, don't commit path changes to `opencode.jsonc`; raise it with the team so the shared layout or an override mechanism can be agreed.

`catalog/services/ai-speckit-orchestrator.code-workspace` is a deliberate VS Code workspace that opens this repository plus all six services. Feature-scoped workspaces are still generated under `.agentic/local/scopes/<feature>/`.

## How this relates to scoped workspaces

OpenCode sessions are **not** scope-limited. Every session sees all six service repositories, and agents may edit them without a prompt. The routing instructions tell the agent to read `specs/<feature>/scope.yaml`, edit only the services it lists and ask before touching any other. That is guidance, not enforcement, the same as for the generated launchers.

## Permissions

The last matching rule wins, and agent rules are applied after the global rules.

- **External directories:** the six service repositories and `/tmp/opencode` are allowed. Any other directory outside this repository asks first, including look-alike repos such as `fieldrep-glue-old` next to the real services.
- **Secret files:** reading `*.pem`, `*.key`, `config/secrets/` and `auth.json` is denied. `.env` files ask first (OpenCode default).
- **Shell:** asks by default. Routine read-only commands are allowed: `git status`, `git diff`, `git log`, `git show`, `git rev-parse`, `git merge-base`, `git branch --show-current`, `ls`, `pwd` and the integrity gate.
- **Publishing:** `git push` is denied, including forms such as `git -C <path> push`. A side effect is that any git command containing the word `push`, such as `git commit -m "fix push"`, is also denied. `git remote`, `git config` and `gh` ask first.
- **MCP tools:** GitHub and Atlassian tools ask first.

Shell directory checks are best effort, so `external_directory` rules are a reliable boundary only for the read, edit, write and patch tools. That is one reason shell asks by default.

## Maintenance

- `.agentic/` is generated and protected by `.agentic/bin/verify-definitions.py`. Do not edit it to change OpenCode behavior; change `opencode.jsonc` instead, or update the `agentic-init` source.
- If an agent is added to or renamed in `.agentic/agents/`, add or rename its entry in `opencode.jsonc`.
- It isn't yet confirmed whether re-running `agentic-init` touches `opencode.jsonc` or `.opencode/`. Check the diff after a re-run.
- The integrity gate and the `.agentic/workflows/` call bare `python`. On Ubuntu machines without it, either install `python-is-python3` (`sudo apt install python-is-python3`) or, without sudo, add a user-level link: `ln -s /usr/bin/python3 ~/.local/bin/python` (`~/.local/bin` must be on `PATH`). As a last resort the routing instructions tell agents to fall back to `python3`.
