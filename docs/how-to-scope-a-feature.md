# How to scope a feature to the services it touches

This orchestrator is a **hub**. It holds the specs, the agents and skills, and a catalog of services. The services themselves stay untouched: no `.agentic/`, no `AGENTS.md`, no Spec Kit files are added to them.

A feature usually touches a few services out of many. You tell the hub which ones, and it generates a workspace and agent instructions for only those.

Contents: [Concepts](#concepts) · [What is committed](#what-is-committed-and-what-is-local) · [One-time setup](#one-time-setup) · [Per-feature workflow](#per-feature-workflow) · [Worked example](#worked-example) · [Maintaining the catalog](#maintaining-the-catalog) · [Limitations](#limitations-and-gotchas) · [Command reference](#command-reference)

## Concepts

| Term | Meaning |
|---|---|
| **Hub** | This repository. One copy of agents, skills and Spec Kit; one place for specs. |
| **Catalog** | `catalog/services/<name>.yaml`: one file per service with its stack, contracts, detected agents and skills, and what it depends on. |
| **Group** | `catalog/groups/<name>.yaml`: services that often change together. A starting point, never a rule. |
| **Scope** | `specs/<feature>/scope.yaml`: the services one feature touches, with a role for each. |
| **Effective agents** | The agents and skills needed by the in-scope services only, worked out from the catalog. |

```mermaid
flowchart LR
    subgraph Hub["ai-speckit-orchestrator (hub)"]
        C["catalog/<br/>services + groups"]
        S["specs/&lt;feature&gt;/<br/>spec, plan, tasks, scope.yaml"]
        A[".agentic/ + .github/skills<br/>agents and skills, once"]
    end
    subgraph Services["Services (unchanged)"]
        Q[questions]
        G1[survey-builder-glue-app]
        F[fieldrep-glue]
        U1[survey-builder-spa]
        U2[field-reporting-responses-spa]
    end
    S -- "scope.yaml picks a few" --> Q
    S --> G1
    S --> U1
    C -. "describes" .-> Services
```

## What is committed and what is local

| Path | Committed? | Purpose |
|---|---|---|
| `catalog/services/*.yaml`, `catalog/groups/*.yaml` | Yes | Shared knowledge about the services |
| `specs/<feature>/` (including `scope.yaml`) | Yes | Spec Kit artifacts and the feature's scope |
| `.agentic/` agents, skills, docs, `integrity-manifest.json` | Yes | Installed once by `agentic-init` |
| `.agentic/local/workspace.yaml` | No (gitignored) | Where each service lives on **your** machine |
| `.agentic/local/scopes/<feature>/` | No (gitignored) | Generated workspace, instructions, launchers (contain local paths) |
| `opencode.jsonc`, `.opencode/` | Yes | OpenCode setup for the hub: references to all services, agents, commands. See [Using OpenCode](using-opencode.md) |
| `catalog/services/ai-speckit-orchestrator.code-workspace` | Yes | VS Code workspace with the hub and all six services, not scope-limited |

## One-time setup

You need the `quest-platform-agentic` repo checked out next to this one. Below, `AGENTIC` is a shorthand for its CLI:

```bash
AGENTIC="python3 ../quest-platform-agentic/tools/agentic-init/agentic-init.py"
```

(`../quest-platform-agentic/agentic-init.sh` works too where Python's `venv` package is installed.)

**1. Install agents and skills into the hub.** Already done for this repo. To refresh after agentic changes:

```bash
$AGENTIC --target . --all --tools agents,codex,claude,copilot --skip-install
```

`--skip-install` skips scanner and Spec Kit tool downloads; this repo already has its own Spec Kit.

**2. Record where services live on your machine and seed their catalog entries.** Only needed for services not yet in the catalog, or on a new machine:

```bash
$AGENTIC scope seed --workspace . \
  --service questions=../eib/managed-overrides/questions \
  --service survey-builder-glue-app=../eib/managed-overrides/survey-builder-glue-app
```

Seeding reads each repo's `catalog-info.yaml`, runs stack detection, lists contract files, and drafts `depends_on` from config files that mention other services. Existing catalog entries are skipped, so this is safe to re-run.

On a new machine where the catalog already exists, only the paths are needed:

```bash
$AGENTIC scope set-path questions=/path/to/questions fieldrep-glue=/path/to/fieldrep-glue
```

**3. Review the drafts.** Open each new `catalog/services/<name>.yaml` and correct `description`, `contracts` and `depends_on`. Every dependency starts as `verified: false`; set it to `true` once a person has confirmed it.

## Per-feature workflow

```mermaid
flowchart TD
    A[Ticket arrives] --> B["Spec Kit: specify<br/>creates specs/&lt;feature&gt; in the hub"]
    B --> C["scope init<br/>choose group and services"]
    C --> D["scope show<br/>review impacted services"]
    D --> E{Scope right?}
    E -- "no: edit scope.yaml" --> D
    E -- yes --> F["scope generate<br/>workspace + launchers"]
    F --> G["Open scoped workspace or launcher<br/>clarify, plan, tasks, implement"]
    G --> H["One branch + PR per service<br/>feature/&lt;feature&gt;"]
    G -. "new service needed" .-> D
```

1. **Create the spec** with Spec Kit in this repo (`speckit-specify`). It creates `specs/<feature>/`. The folder name is the feature name used everywhere below.

2. **Scope it.** Name the group and the services you expect to touch. Roles are free text (`owner`, `consumer`, `contract-only`, ...).

   ```bash
   $AGENTIC scope init --workspace . --feature <feature> --group survey-diy \
     --services questions,fieldrep-glue --role fieldrep-glue=owner
   ```

   Without `--services`, every member of the group is listed so you can trim it. This writes `specs/<feature>/scope.yaml`.

3. **Check the impact.**

   ```bash
   $AGENTIC scope show --workspace . --feature <feature>
   ```

   The report lists the in-scope services, integrations between them, the agents and skills they need, and a **possibly impacted** list: services outside the scope that consume or provide something an in-scope service uses, plus unused group members. These are suggestions. A person decides. Add `--strict` to exit non-zero on warnings.

4. **Generate the scoped setup.**

   ```bash
   $AGENTIC scope generate --workspace . --feature <feature>
   ```

   Output, under `.agentic/local/scopes/<feature>/`:

   | File | Use |
   |---|---|
   | `scope.md` | The rules and facts for this feature, for any agent |
   | `scope.instructions.md` | Same, with `applyTo` front matter for VS Code |
   | `<feature>.code-workspace` | VS Code workspace: the hub plus only the in-scope services |
   | `claude.sh`, `codex.sh`, `copilot.sh` | CLI launchers starting in the hub with `--add-dir` for each in-scope service |

5. **Work in the scoped setup.** Open the `.code-workspace` in VS Code, or run a launcher from a terminal. Run `speckit-clarify`, `speckit-plan`, `speckit-tasks` and `speckit-implement` as usual. The generated `scope.md` tells agents to:
   - change code only in in-scope services;
   - stop and propose a scope change rather than editing any other service;
   - integrate with out-of-scope services through their contracts only;
   - group `tasks.md` under one `## Service: <name>` heading per service;
   - use `feature/<feature>` as the branch name in every in-scope service.

6. **Deliver.** Each service has its own branch, PR and rollout, as the [constitution](../.specify/memory/constitution.md) requires. Specs stay in this repo, not in the services.

**If the scope changes mid-feature**, edit `specs/<feature>/scope.yaml` (add or remove a service), run `scope show`, then `scope generate` again. `scope init` refuses to overwrite an existing scope unless you pass `--force`.

## Worked example

The `survey-diy` group has six services. The catalog drafts these integrations (all still `verified: false`):

```mermaid
flowchart LR
    BSPA[survey-builder-spa] -->|http| BGLUE[survey-builder-glue-app]
    BGLUE -->|http| Q[questions]
    RSPA[field-reporting-responses-spa] -->|http| FGLUE[fieldrep-glue]
    FGLUE -->|http| Q
    Q -. events .-> FGLUE
    BSPA -.-> AISG[("ai-survey-generator<br/>external")]
    BGLUE -.-> AISG
    RSPA -.-> PRG[("postrep-glue<br/>external")]
    PSPA[participation-spa] -->|http| Q
    PSPA -->|http| BGLUE
    PSPA -. postMessage .-> BSPA
    PSPA -.-> MAIN[("main-app<br/>external")]
```

Take a reporting-side feature that touches three of the six services:

```bash
$AGENTIC scope init --workspace . --feature DIY-9869-multitext --group survey-diy \
  --services questions,fieldrep-glue,field-reporting-responses-spa --role fieldrep-glue=owner
$AGENTIC scope show --workspace . --feature DIY-9869-multitext
```

`scope.yaml`:

```yaml
feature: DIY-9869-multitext
group: survey-diy
services:
  - name: questions
    role: change
  - name: fieldrep-glue
    role: owner
  - name: field-reporting-responses-spa
    role: change
```

The report (abridged):

```text
integrations between in-scope services:
  - field-reporting-responses-spa -> fieldrep-glue via http (unverified)
  - fieldrep-glue -> questions via http (unverified)
  - questions -> fieldrep-glue via events (unverified)
not in scope but possibly impacted (suggestions; confirm):
  - postrep-glue: provider of field-reporting-responses-spa (http)
  - survey-builder-glue-app: consumer of questions (http); member of group survey-diy
  - survey-builder-spa: member of group survey-diy
```

The builder services are flagged because `survey-builder-glue-app` also calls `questions`. If the feature changes a `questions` contract that the builder uses, add it to `scope.yaml`. Otherwise leave it out, and the agents will not touch it.

## Maintaining the catalog

- **Add a service:** `scope seed --service <name>=<path>`, review the file, add it to any groups it belongs in.
- **Add or change a group:** edit `catalog/groups/<name>.yaml` (`services`, optional extra `agents` and `skills`).
- **Confirm a dependency:** set `verified: true` and fix `via` (`http`, `events`, ...) and `contract`. Put the evidence in `evidence`.
- **Dependency on something not in the catalog:** add `external: true` to the entry so it does not warn.
- **Do not use `seed --force` on a reviewed entry.** It regenerates the file and discards your edits.
- **Stack changes:** detected agents and skills are a snapshot from seeding. Re-seed into a scratch copy and merge by hand if a service's stack changes a lot.

Catalog files use a small YAML subset: block maps and lists, inline flat lists (`[a, b]`), scalars and comments. Anchors, multi-line strings and flow maps are not supported.

## Limitations and gotchas

- **Dependencies are drafts.** They come from config files and a manual read of the code. A missing edge means a missing impact suggestion.
- **Detected skills are noisy.** PHP services with a Node asset pipeline also pick up frontend skills. It only widens the recommended list.
- **Launchers are POSIX shell.** On Windows run them from WSL or Git Bash.
- **Claude Code only reads `.claude/` config from its working directory**, which is why launchers start in the hub and add services with `--add-dir`.
- **`chat.instructionsFilesLocations`** (the VS Code setting that loads `scope.instructions.md`) has not been verified in your VS Code version. If the instructions do not load, attach `scope.md` to the chat.
- **Scope is guidance, not enforcement.** It narrows what agents see and tells them the rules; it does not block edits at the file-system level.
- **OpenCode is not scope-limited.** `scope generate` produces no OpenCode launcher. OpenCode sessions started in the hub see all catalogued services and follow `scope.yaml` as an instruction only. See [Using OpenCode](using-opencode.md).
- **Service names must match in three places:** the catalog `name`, the key in `.agentic/local/workspace.yaml`, and the reference alias in `opencode.jsonc`. When you add a service, update all three.

## Command reference

All commands take `--workspace <hub>` (default: current directory).

| Command | Purpose |
|---|---|
| `scope seed --service NAME=PATH [--force]` | Draft catalog entries and record local paths |
| `scope set-path NAME=PATH ...` | Record local paths only |
| `scope init --feature F [--group G] [--services a,b] [--role NAME=ROLE] [--force]` | Create `specs/F/scope.yaml` |
| `scope show --feature F [--strict]` | Report scope, agents, skills and possibly impacted services |
| `scope generate --feature F` | Write the workspace, instructions and launchers |

Implementation and tests: `quest-platform-agentic/tools/agentic-init/agentic_init/scope.py` and `tests/test_scope.py`.
