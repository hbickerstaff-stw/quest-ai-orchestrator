---
name: structural-narrative
description: Run in the structural-refactor workflow after characterization-capture and before implementation. The engineer describes in their own words what moves where; the agent organizes the description, fills gaps from the repository, and asks only about the genuinely risky elements such as new DbContext wiring, connection configuration, migrations and dependency-injection registration.
workflow: structural-refactor
---

# Structural Narrative

Follow the shared conventions in `development-workflow-conventions.md`. They are binding here and are not restated below. Every question to the engineer follows "Asking a question — self-contained context" in those conventions.

## Goal

Capture the plan for a structural refactor at the cost it deserves. An experienced engineer moving a table, its models and its repository into a new project should spend minutes here, not an hour.

Dropped deliberately: exhaustive file and dependency lists, generic risk interrogation, hot-path and load-profile questions.

## Inputs

- The ticket key, passed by the workflow.
- `specs/<ticket-key>/change-intake.md` and `specs/<ticket-key>/characterization.md`.
- The repository and the application documentation set, read-only.

## Sequence

1. Ask: *"Describe what is moving where, in your own words."*
2. Organize the answer into a short list of moves: from → to, for code, namespaces, projects and tables.
3. **Fill gaps.** From the repository, name anything that the moves imply but the engineer did not mention — for example, a consumer of a moved type in another project. Present each as an observation and ask whether it is in scope.
4. **Risky elements only.** Ask one focused question for each of the following that the moves touch, and nothing else:
	- a new or split `DbContext`, or any change to its model configuration;
	- connection strings or connection configuration;
	- migrations, including which context owns which history;
	- dependency-injection registration and service lifetimes.
	Hedges are challenged; at most `interrogation.max_follow_ups` per question.
5. Play the narrative back as one confirmed paraphrase.
6. Append a `## Structural narrative` section to `specs/<ticket-key>/change-intake.md`.
7. Record via `jira-worklog` (`step=narrative`, `outcome=complete`, or `blocked` where a risky-element question is `open`).

## Outputs

- The `## Structural narrative` section of `specs/<ticket-key>/change-intake.md`, read by `refactor-review`.
- A `step=narrative` Jira comment.
