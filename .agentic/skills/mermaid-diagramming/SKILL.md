---
name: mermaid-diagramming
description: Create, edit, review, and troubleshoot Mermaid diagrams for architecture, workflows, sequences, classes, state machines, entity relationships, timelines, Gantt plans, Git history, and documentation visuals.
---

# Mermaid Diagramming

## Purpose

Produce clear, maintainable text-based diagrams using Mermaid syntax.

## Use When

- Creating diagrams for documentation, design notes, README files, runbooks, or architecture records.
- Converting prose, code, workflows, APIs, database models, or system behavior into Mermaid diagrams.
- Reviewing or fixing Mermaid syntax, layout, labels, direction, or readability.
- Choosing between Mermaid diagram types.

## Inputs

- Diagram goal and intended audience
- Entities, actors, systems, steps, states, events, dependencies, or relationships
- Target format or host, such as Markdown, GitHub, documentation site, or rendered SVG
- Existing Mermaid source when editing or debugging

## Process

1. Choose the simplest diagram type that fits the information.
2. Prefer readable labels and stable identifiers over clever shorthand.
3. Keep diagrams scoped to one purpose; split large diagrams when the reader must trace too many edges.
4. Use directional layout intentionally for flowcharts and architecture-style diagrams.
5. Quote labels that contain punctuation, brackets, or characters likely to confuse the parser.
6. Avoid styling unless it clarifies meaning or matches an explicit documentation need.
7. Validate syntax and inspect rendered output when the target environment supports rendering.

## Diagram Selection

- Use `flowchart` for processes, architecture, dependencies, and decision flow.
- Use `sequenceDiagram` for interactions over time between actors or services.
- Use `classDiagram` for object models, types, interfaces, and inheritance.
- Use `stateDiagram-v2` for lifecycle states and transitions.
- Use `erDiagram` for relational data models.
- Use `gantt` or `timeline` for schedules and milestones.
- Use `gitGraph` for branch and release history.

## Outputs

- Mermaid code block
- Explanation of diagram type and assumptions when useful
- Syntax or rendering fixes
- Readability improvements for labels, grouping, and layout

## Documentation

- [Mermaid documentation](https://mermaid.js.org/intro/)
- [Syntax and configuration](https://mermaid.js.org/intro/syntax-reference.html)
- [Flowcharts](https://mermaid.js.org/syntax/flowchart.html)
- [Sequence diagrams](https://mermaid.js.org/syntax/sequenceDiagram.html)
- [Class diagrams](https://mermaid.js.org/syntax/classDiagram.html)
- [State diagrams](https://mermaid.js.org/syntax/stateDiagram.html)
- [Entity relationship diagrams](https://mermaid.js.org/syntax/entityRelationshipDiagram.html)
- [Mermaid Live Editor](https://mermaid.live/)
