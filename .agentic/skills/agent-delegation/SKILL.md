---
name: agent-delegation
description: Select appropriate subject-matter expert agents, write precise delegation prompts, define context boundaries, specify expected outputs, and manage handoffs for multi-agent work.
---

# Agent Delegation

## Purpose

Delegate work to SME agents in a way that produces useful, verifiable, and integrable outputs.

## Use When

- A task requires specialized expertise.
- Multiple agents or skills need to work in parallel or sequence.
- Delegated work needs clear scope, output format, and validation criteria.
- SME outputs must be compared or integrated later.

## Inputs

- Overall objective and current state
- Task breakdown and dependencies
- Available SME agents, skills, tools, and constraints
- Required output format and validation standard

## Process

1. Match each task to the narrowest suitable SME expertise.
2. Provide only the context needed for the SME to complete the task.
3. State the objective, scope boundaries, expected output, and acceptance criteria.
4. Identify dependencies on other delegated tasks.
5. Ask for evidence, assumptions, and residual risks in the SME output.
6. Avoid leaking expected answers when independent validation matters.
7. Track delegated tasks until each has a usable result or a clear blocker.

## Delegation Prompt Shape

- Objective
- Context
- Scope
- Required output
- Validation criteria
- Known constraints
- Handoff expectations

## Outputs

- SME selection rationale
- Delegation prompts
- Handoff contracts
- Completion and blocker tracking
- Validation checklist for returned work

## Documentation

- [Spec Kit integrations](https://github.github.io/spec-kit/)
- [GitHub Spec Kit repository](https://github.com/github/spec-kit)
- [Model Context Protocol documentation](https://modelcontextprotocol.io/docs)
