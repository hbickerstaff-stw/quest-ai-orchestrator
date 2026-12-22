# How to scope a feature to the services it touches

A feature usually touches a few Quest services out of many. You record which ones in a `scope.yaml` next to the feature's spec, and `bin/qai` reports impact and generates scoped instructions.

## Where things live

| What | Where | Committed? |
| --- | --- | --- |
| Service catalog | `quest-ai-orchestrator/catalog/services/<name>.yaml` | Yes |
| Service groups | `quest-ai-orchestrator/catalog/groups/<name>.yaml` | Yes |
| Spec, plan, tasks, checklists | `quest-ai-speckit/specs/<feature>/` | Yes |
| Feature scope | `quest-ai-speckit/specs/<feature>/scope.yaml` | Yes |
| Your checkout paths | `quest-ai-orchestrator/local/workspace.yaml` | No |
| Generated scope instructions | `quest-ai-orchestrator/local/scopes/<feature>/` | No |

The catalog never holds local paths. Each catalog entry has a GitHub `repo:` slug, which `bin/qai init` matches against your checkouts' git remotes, so your folder layout doesn't matter.

```mermaid
flowchart LR
    subgraph Orch["quest-ai-orchestrator"]
        C["catalog/"]
        Q["bin/qai"]
        L["local/ (yours)"]
    end
    subgraph Spec["quest-ai-speckit"]
        S["specs/&lt;feature&gt;/<br/>spec, plan, tasks, scope.yaml"]
    end
    Q --> C
    Q --> L
    Q --> S
    S -- "scope picks a few" --> Services["service repositories"]
```

## One-time setup

From the `quest-ai-orchestrator` root:

```bash
bin/qai init --scan ~/code
bin/qai doctor
```

Or run `/setup projects` in OpenCode.

## Per-feature workflow

1. **Create the spec** with Spec Kit (`speckit-specify`) in `quest-ai-speckit`. The folder name under `specs/` is the feature name.
2. **Scope it:**
   ```bash
   bin/qai scope init --feature <feature> --group survey-diy \
     --services questions,fieldrep-glue --role fieldrep-glue=owner
   ```
   Without `--services`, every member of the group is listed so you can trim it. Or run `/scope <change>` and let the agent propose it.
3. **Check the impact:**
   ```bash
   bin/qai scope show --feature <feature> [--strict]
   ```
   It lists in-scope services, integrations between them, recommended agents and skills, and services that are **possibly impacted** (consumers, providers, other group members). These are suggestions; a person decides. Services you haven't checked out are reported as warnings.
4. **Generate scoped instructions (optional):**
   ```bash
   bin/qai scope generate --feature <feature>
   ```
   Writes `local/scopes/<feature>/scope.md` and a VS Code workspace with this repo, `quest-ai-speckit` and the in-scope services you have checked out.
5. **Work:** run the remaining Spec Kit stages, then make changes in each in-scope service. Use one branch `feature/<feature>` and one PR per service.

If the scope changes mid-feature, edit `scope.yaml` and run `scope show` again.

## Example dependencies

The `survey-diy` group has six services. The catalog drafts these integrations (all `verified: false`):

```mermaid
flowchart LR
    BSPA[survey-builder-spa] -->|http| BGLUE[survey-builder-glue-app]
    BGLUE -->|http| Q[questions]
    RSPA[field-reporting-responses-spa] -->|http| FGLUE[fieldrep-glue]
    FGLUE -->|http| Q
    Q -. events .-> FGLUE
    PSPA[participation-spa] -->|http| Q
    PSPA -->|http| BGLUE
    PSPA -. postMessage .-> BSPA
    BSPA -.-> AISG[("ai-survey-generator<br/>external")]
    RSPA -.-> PRG[("postrep-glue<br/>external")]
    PSPA -.-> MAIN[("main-app<br/>external")]
```

## Maintaining the catalog

- **Add a service:** `bin/qai add-service <name> <path> --group <group>`. Review the drafted `description` and `depends_on` edges, then commit the catalog change. Teammates pick it up with `bin/qai init` or `set-path`.
- **Confirm a dependency:** set `verified: true`, fix `via` (`http`, `events`, `postMessage`, ...) and `contract`, and put the evidence in `evidence`.
- **Dependency outside the catalog:** add `external: true`.
- Catalog files use a small YAML subset: block maps and lists, inline flat lists (`[a, b]`), scalars and comments.

## Limitations

- Dependencies are drafts from config files and code reading; a missing edge means a missing impact suggestion.
- Scope is guidance, not enforcement. OpenCode sessions see every registered service.
