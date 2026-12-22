---
name: spec-kit
description: Use GitHub Spec Kit for spec-driven development, including project initialization, constitutions, specifications, plans, tasks, implementation, analysis, checklists, convergence, integrations, extensions, presets, and agent-neutral SDD workflows.
---

# Spec Kit

## Purpose

Use GitHub Spec Kit to drive implementation from specifications, plans, and tasks instead of ad hoc coding prompts.

## Use When

- Starting or converting a project to Spec Kit or spec-driven development.
- Creating or refining a constitution, feature specification, implementation plan, or task breakdown.
- Running the Spec Kit workflow: specify, clarify, plan, tasks, analyze, checklist, implement, converge.
- Configuring Spec Kit for different coding agents, generic integrations, extensions, presets, or local overrides.
- Checking whether implementation still matches the spec, plan, and generated tasks.

## Inputs

- Repository context and target integration
- Product goal, feature request, user scenarios, constraints, and non-goals
- Existing `.specify/` content, specs, plans, tasks, checklists, and templates
- Technology choices, architecture constraints, test requirements, and delivery criteria
- Spec Kit CLI version, installation method, and command output

## Process

1. Confirm the installed Spec Kit version, integration, repository state, and `.specify/` structure before changing generated artifacts.
   - The managed CLI is pinned to 1.0.6 with Python 3.11. Use `.agentic/tools/bin/specify` or `.agentic/tools/bin/specify.exe`; installing the CLI does not itself migrate existing templates or specifications.
2. Use the workflow in order unless there is a clear reason to resume at a later phase: constitution, specify, clarify, plan, tasks, analyze/checklist, implement, converge.
3. Keep specifications focused on what and why; keep technical stack, architecture, and implementation details in the plan.
4. Use clarification before planning when requirements are ambiguous, conflicting, or missing acceptance criteria.
5. Ensure tasks are actionable, ordered, testable, and traceable back to the specification and plan.
6. Treat the generated spec, plan, and tasks as living artifacts; update them when implementation decisions change.
7. Use extensions for added capabilities and presets for changing templates or terminology.
8. Prefer project-local overrides for one-off project changes instead of creating a reusable preset too early.

## Outputs

- Spec Kit initialization or configuration guidance
- Constitution, specification, plan, task list, checklist, or convergence updates
- Integration, extension, preset, or template recommendations
- Traceability notes connecting requirements, tasks, tests, and implementation
- Verification steps and remaining spec-code drift risks

## Documentation

- [GitHub Spec Kit documentation](https://github.github.io/spec-kit/)
- [GitHub Spec Kit repository](https://github.com/github/spec-kit)
- [Spec Kit README](https://github.com/github/spec-kit/blob/main/README.md)
- [Specification-Driven Development overview](https://github.com/github/spec-kit/blob/main/spec-driven.md)
- [Spec Kit releases](https://github.com/github/spec-kit/releases)
