# Skill Schema

Use one `SKILL.md` file per skill. Keep definitions vendor-neutral so they can be adapted to different agent platforms.

## Required Frontmatter

```yaml
---
name: skill-name
description: Short description of what the skill enables and when to use it.
---
```

## Recommended Body Sections

- `# Skill Name`
- `## Purpose`
- `## Use When`
- `## Inputs`
- `## Process`
- `## Outputs`
- `## Documentation`

## Workflow Skill Section Set

Some skills are steps in an ordered workflow rather than standalone capabilities. These skills run a fixed pattern: automated scan, draft output, developer review, finalized output written to disk. They need a stricter contract than the recommended sections above, because a later step depends on the exact files an earlier step produced.

A workflow skill uses this section set instead of the recommended one:

- `# Skill Name`
- `## Goal`
- `## Inputs`
- `## Detection Logic`
- `## Developer Questions`
- `## Output Template`
- `## Acceptance Criteria`
- `## Edge Cases`
- `## Frequency`

Additional frontmatter for workflow skills:

```yaml
---
name: skill-name
description: Short description of what the skill enables and when to use it.
workflow: workflow-name
---
```

### Workflow Skill Rules

- Declare the owning workflow in the `workflow` frontmatter key so the skill can be traced back to its sequence.
- Write every developer question verbatim, as the words the agent should say. Presentation may be reformatted per tool; the substance must not change.
- Write output templates as literal fenced blocks showing the exact file structure, with placeholders in angle brackets.
- State acceptance criteria as verifiable conditions, not aspirations.
- Keep detection logic concrete enough to implement without inferring intent: name the files parsed, the patterns matched, and the classification rules applied.
- Do not restate cross-cutting conventions in each skill. Link to the shared conventions document instead.

## Rules

- Use lowercase hyphenated skill names.
- Link to public documentation when available.
- Avoid platform-specific tool names unless the skill is explicitly about that tool.
- Keep operational guidance in the skill body and long references in linked documentation.
- Use either the recommended section set or the workflow skill section set, not a mixture of both.
