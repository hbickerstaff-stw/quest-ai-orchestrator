# Workflow Schema

Use one `WORKFLOW.md` file per workflow, in its own folder under `workflows/`. A workflow is an ordered sequence of skills that produce a coherent set of artifacts together. Keep workflows vendor-neutral and reference skills by their canonical folder names.

A workflow exists when the order of skills matters, when later steps consume the outputs of earlier ones, or when the sequence has state that survives between runs. A group of skills that can be used independently in any order is not a workflow.

## Required Frontmatter

```yaml
---
name: workflow-name
description: Short description of what the workflow produces and when to run it.
skills:
  - first-skill
  - second-skill
---
```

The `skills` list is ordered. It is the authoritative execution sequence.

## Recommended Body Sections

- `# Workflow Name`
- `## Purpose`
- `## Use When`
- `## Modes`
- `## Sequence`
- `## Outputs`
- `## State Between Runs`
- `## Conventions`
- `## Deferred`

## Section Guidance

- `## Modes`: Describe each supported mode and what changes between them, such as the target or the output destination. Omit if the workflow has a single mode.
- `## Sequence`: List the skills in execution order with a one-line note on what each contributes and what it depends on. This mirrors the frontmatter `skills` list in readable form.
- `## State Between Runs`: Name the files that carry state forward, and say which skill reads and writes each. Omit if the workflow is stateless.
- `## Conventions`: Link to the shared conventions document rather than restating rules that individual skills also follow.
- `## Deferred`: Record known gaps that are intentionally out of scope, so a reader can tell a deliberate omission from an oversight.

## Rules

- Use lowercase hyphenated workflow names.
- Keep the folder name and the `name` frontmatter value identical.
- Reference skills by canonical skill name, and only reference skills that exist.
- Keep the ordered `skills` frontmatter list and the `## Sequence` section consistent with each other.
- Put per-step detail in the skill files, not the workflow file. The workflow describes order, modes, and state; the skills describe behavior.
- Record cross-cutting conventions once in a shared document that skills link to, rather than duplicating them per skill.
- Note any intentional gap in the sequence so a reader does not assume content was lost.
