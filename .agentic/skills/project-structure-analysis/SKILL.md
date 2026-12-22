---
name: project-structure-analysis
description: Determine and document the verified purpose of each project in a solution, produce per-project READMEs backed by evidence, and establish the documentation master index.
workflow: application-documentation
---

# Project Structure Analysis

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Determine and document the purpose of each project and significant folder in the solution. This is the deep, one-time structural analysis step, and the point at which the documentation master index is established.

Project purpose is verified against file contents, never asserted from naming alone.

## Inputs

- Full repository tree.
- The solution file, where present, to enumerate projects authoritatively. This is preferred over directory walking alone, since not every folder is a project.
- `application-description.md`, as interpretive context.
- `documentation-intake.md`, for existing hand-written architecture material.

## Detection Logic

1. Read `application-description.md` first and hold its purpose, scope, and complexity notes as working context for everything that follows. Structural findings are framed against this account rather than presented as discovered in isolation.
2. Enumerate projects from the solution file where available. This gives an authoritative list distinct from incidental folders such as `docs/` or `scripts/`. Where no solution file exists, enumerate by project manifest, and record the method used.
3. For each project, use a higher-capability model and **read a representative sample of files**, not just filenames. For a project named `Domain`, open several classes and confirm they contain business logic rather than assuming from the name. Folder and project naming conventions such as Models, Domain, Repository, Infrastructure, and Shared are hints, not sources of truth. Naming drift is common and must be verified against actual contents.
4. Record per project: its role and purpose as one paragraph, its key dependencies on other projects in the same solution derived from project references, and two to four representative files that best illustrate its purpose for later reference by other skills.
5. Where the number of projects is high relative to a typical service, relate that structural fact back to the application description in the narrative, for example noting that a solution containing twenty-two projects is consistent with its stated role as a core integration hub covering several distinct responsibilities. Do not present the count as a bare, uncontextualised fact.
6. Where `documentation-intake.md` records existing hand-written architecture material, cross-check it against what was found. Record agreement, contradiction, or additional detail the code does not carry. Do not overwrite the hand-written file.
7. Record any project present in the repository but absent from the solution file, and any project referenced by the solution file but missing from disk.

## Developer Questions

Asked per project, only where the agent's confidence is low or the contents contradict the naming convention:

- *"I've inferred that `<ProjectName>` is responsible for `<inferred purpose>`, based on `<evidence>`. Is that accurate, or does this project serve a different purpose?"*

One general catch-all at the end:

- *"Is there anything about the overall solution structure I've misunderstood or missed?"*

Do not ask about every project. A project whose contents clearly match its stated purpose needs no confirmation, and asking indiscriminately trains the developer to answer without reading.

## Output Template

### Whole-application view

Written to `<resolved-root>/architecture.md`.

```
Generated: <date>
Skill: project-structure-analysis
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Architecture Overview

## Purpose & Context
<summary drawn from application-description.md — role in the ecosystem, and any scope/complexity notes relevant to interpreting the structure below>

<narrative: how the projects fit together, request flow at a high level>

## Projects
| Project | Purpose (one line) | Key dependencies |
|---|---|---|

## Structural Notes
- <e.g. project present on disk but not in the solution file>

<or "None.">

## Existing Documentation Cross-Check
- <hand-written file> — <agrees | contradicts, with detail | adds detail not derivable from code>

<or "No existing architecture documentation found.">
```

### Per project

Written to `<ProjectPath>/README.md`.

```
Generated: <date>
Skill: project-structure-analysis
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <ProjectName>

## Purpose
<paragraph>

## Depends On
- <other projects, if any>

## Representative Files
- <path> — <why it's representative>
```

### Master index

Written to `<resolved-root>/index.md`. Established here and appended to by later skills.

```
Generated: <date>
Skill: project-structure-analysis
Reviewed-by: <developer/unconfirmed>
Sources: None

# Documentation Index

## Structure
- Architecture: architecture.md
- Projects: see individual README.md per project

## Database
<populated by database-documentation>

## Functional Areas
<populated by functional-area-mapping>

## Testing
<populated by testing-documentation>

## Performance
<populated by performance-documentation>

## Security
<populated by security-documentation>
```

## Acceptance Criteria

- Every project listed in the solution file has a corresponding README.
- No project's purpose is asserted purely from its name. Each has at least one cited piece of supporting evidence from its contents.
- A high project count is related back to the application description rather than presented without context.
- The master index is created, with placeholder sections for every later skill, so an incomplete workflow run is visibly incomplete rather than silently partial.
- A per-project README never overwrites an existing hand-written README. Where one exists, its content is preserved and cited per the conventions document.
- Projects present on disk but absent from the solution file, or vice versa, are recorded under structural notes.

## Edge Cases

- **An existing hand-written README already exists in a project directory.** Never overwrite it. Preserve it, cite it as a source, and record any contradiction between it and the observed contents.
- **No solution file exists**, common in PHP, Node, and Go repositories. Enumerate by manifest or by convention for that ecosystem, and record the enumeration method so a reader knows the list may be less authoritative.
- **A project whose contents contradict its name**, for example a project named `Utilities` containing core domain logic. This is exactly the case the developer question exists for. Record both the name and the verified purpose, and flag the drift rather than quietly documenting the real purpose as though the name were fine.
- **A very large solution** where reading a representative sample of every project is impractical in one pass. Prioritise projects that other projects depend on most heavily, record which projects received a lighter review, and do not present a shallow review as a thorough one.
- **Generated, vendored, or scaffolded projects.** Record them, but mark them as generated so a reader does not expect hand-authored intent behind their structure.
- **A project that is genuinely empty or a placeholder.** Record it as such rather than inventing a purpose for it. An empty project is a finding worth surfacing.
- **Multiple solution files** covering overlapping project sets. Ask which is authoritative rather than merging them, and record the answer.
- **Test projects.** Include them in the enumeration with their purpose recorded, but leave coverage analysis to the testing skill rather than duplicating it here.

## Frequency

Write once per application. Re-run only after a material structural refactor.
