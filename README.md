# quest-ai-orchestrator

The starting point for AI-assisted work across the Quest services. Start OpenCode from this repository's root.

It provides:

- **A service catalog** (`catalog/`): what each service is, its contracts and dependencies. No local paths.
- **Per-engineer mapping** (`bin/qai`): finds your checkouts by git remote, wherever they live, and generates your OpenCode references and permissions.
- **Agents, skills and commands** (`.agentic/`, `.opencode/`): specialist reviewers, `/scope`, `/impact`, `/review-service`, `/setup` and `/timesheet`.

Specs live in a separate repository, `quest-ai-speckit`, which this one uses as a reference.

## Getting started

1. Clone this repository and `quest-ai-speckit`, plus the service repositories you work on, anywhere you like.
2. From this repository's root, run:
   ```bash
   bin/qai init --scan ~/code
   ```
   Use `--scan` once per folder that holds checkouts, and `--speckit <path>` if `quest-ai-speckit` isn't found.
3. Start OpenCode here (`opencode`) and run `/setup` for a guided version of the above, optional timesheet setup and a health check.

## Documentation

- [Using OpenCode with this repository](docs/using-opencode.md)
- [Scoping a feature to the services it touches](docs/how-to-scope-a-feature.md)
