---
name: documentation-maintenance
description: Discover, assess, create, update, and verify documentation impacted by software changes, including READMEs, user guides, developer docs, API docs, runbooks, architecture notes, diagrams, examples, changelogs, comments, and specifications.
---

# Documentation Maintenance

## Purpose

Keep documentation accurate, useful, and synchronized with the software or process it describes.

## Use When

- Any task changes behavior, configuration, setup, APIs, schemas, dependencies, workflows, operations, or architecture.
- Documentation may be stale, missing, contradictory, or too vague to support users or maintainers.
- A change needs release notes, migration notes, examples, diagrams, runbooks, or updated specs.
- Reviewing whether a task requires documentation updates.

## Inputs

- The task objective, implementation changes, and verification evidence
- Existing documentation structure and project-specific style conventions
- Source-of-truth artifacts such as code, APIs, schemas, config, tests, specs, examples, and runbooks
- Target audience, such as users, developers, operators, integrators, or maintainers

## Process

1. Locate the target repository's existing documentation surfaces before writing new docs.
2. Identify which audiences are affected by the change.
3. Compare the change against existing docs, examples, diagrams, comments, specs, and operational material.
4. Update the smallest set of documentation needed to keep behavior, commands, contracts, and constraints accurate.
5. Prefer the repository's established structure, terminology, formatting, and style.
6. Include concrete commands, examples, defaults, inputs, outputs, errors, and migration steps when they help the audience act.
7. Remove or revise stale documentation instead of adding contradictory new text.
8. Verify links, commands, names, and generated artifacts when practical.
9. If no documentation change is needed, state the reason.

## Documentation Surfaces

- README and getting-started docs
- User guides, tutorials, and examples
- Developer setup, contribution, and testing docs
- API references, schemas, contracts, and generated docs
- Architecture decision records and design notes
- Runbooks, deployment docs, monitoring docs, and troubleshooting guides
- Diagrams and visual documentation
- Changelogs, release notes, and migration guides
- Inline comments only when they explain non-obvious behavior

## Outputs

- Documentation impact assessment
- Documentation updates or requested updates
- Link, command, and consistency checks
- Notes on stale docs, missing docs, or deliberate no-doc decisions

## Documentation

- [Google developer documentation style guide](https://developers.google.com/style)
- [Microsoft Writing Style Guide](https://learn.microsoft.com/en-us/style-guide/welcome/)
- [Diataxis documentation framework](https://diataxis.fr/)
- [Write the Docs guide](https://www.writethedocs.org/guide/)
