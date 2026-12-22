# Agent Schema

Use one Markdown file per agent definition. Keep agents vendor-neutral and reference skills by their folder names.

## Required Frontmatter

```yaml
---
name: agent-name
description: Short description of the agent role.
skills:
  - skill-name
---
```

## Recommended Body Sections

- `# Agent Name`
- `## Role`
- `## Responsibilities`
- `## Operating Principles`
- `## Delegation`
- `## Coordination`
- `## Required Reviewers`
- `## Skills`
- `## Handoff Criteria`

## Delegation Matrix

Use `docs/delegation-matrix.md` as the canonical cross-agent routing map. Individual agent files may include `## Delegation`, `## Coordination`, and `## Required Reviewers` sections for local behavior, but the matrix should hold the global routing view.

## Rules

- Avoid vendor-specific model names, APIs, and tool assumptions.
- Keep agent responsibilities role-based rather than platform-based.
- Reference skills by canonical skill name.
- Reference other agents by canonical agent name in body sections, not frontmatter.
- Keep `skills` and agent references separate: skills are capabilities; agents are roles that can own delegated work.
- Put delegation behavior in Markdown body text so it remains readable by any LLM or agent system, even when YAML frontmatter is ignored.
