---
name: characterization-capture
description: Pin down what the affected code does today as tagged characterization tests, so a change can be checked against unchanged behaviour. Runs at the start of structural-refactor and re-engineering, and at the end of feature-development as a check that the acceptance criteria fully describe the behaviour delivered.
workflow: assisted-development
---

# Characterization Capture

This skill has its own narrow exception to the write scope: it may create new test files, and nothing else.

**Used by:** `structural-refactor` and `re-engineering` in `baseline` mode before implementation, and `feature-development` in `gap-check` mode after `implementation-review`. It is declared under `assisted-development` because it is shared; the calling sub-workflow passes the mode.

## Goal

Record current behaviour as code. Characterization tests are documentation: they do not assert that behaviour is correct, and an existing bug may be captured deliberately. Their value is that a later change which alters behaviour makes one of them fail or forces it to be edited, and both are detectable deterministically.

Out of scope: fixing behaviour, editing existing tests, editing production code, deleting tests.

## Modes

- **`baseline`** — used by `structural-refactor` and `re-engineering`, before implementation. In `re-engineering`, give priority to hot paths and load-sensitive areas named in `goal-framing`.
- **`gap-check`** — used by `feature-development`, after `implementation-review`. Captures the behaviour of the finished change and maps it to acceptance criteria.

## Inputs

- A Jira ticket key and mode, passed by the calling workflow.
- Affected areas: from `specs/<ticket-key>/change-intake.md` in `baseline` mode; from the change set of the branch against `git.base_branch` in `gap-check` mode.
- In `gap-check` mode, the acceptance criteria through the Atlassian MCP, using the field mapping in `workflows/assisted-development/WORKFLOW.md`.
- The repository, read-only except for new test files.

## Tagging

One category name across frameworks: `Characterization`.

| Framework | Form |
|---|---|
| xUnit | `[Trait("Category", "Characterization")]` |
| NUnit / MSTest | `[Category("Characterization")]` / `[TestCategory("Characterization")]` |
| JUnit 5 | `@Tag("Characterization")` |
| pytest | `@pytest.mark.characterization` |
| Vitest / Playwright | `characterization` tag in the test title or tag option |

## Sequence

1. **Test location and framework.** Identify the test project, folder and framework for each affected area and ask the engineer to confirm. Nothing is written until they do. Where an area has no test project, ask the engineer where tests should live; creating a test project is the engineer's job, not this skill's.
2. **Existing coverage.** For each affected area, list its public entry points and the existing tests that exercise them. Coverage is sufficient when every public entry point has at least one test that exercises it.
3. **Propose.** For each uncovered entry point, propose a characterization test that asserts the observed current output or side effect. Show each proposal; the engineer confirms, amends or declines it. A declined proposal is recorded with the engineer's reason.
4. **Write.** Create only the confirmed tests, as new files, each tagged `Characterization`. Never edit an existing file.
5. **Deterministic check.**
	- `baseline`: run the new tests against the base commit of the change. Where the branch already has commits, use a temporary `git worktree` of the base commit, copy the new test files into it, run them, and remove the worktree; never check out or reset the engineer's working tree. A test that fails there does not record current behaviour; report it and remove it from the capture. Do not alter production code to make it pass.
	- `gap-check`: run the new tests on the branch head; same rule.
6. **Hash.** Compute a SHA-256 hash of every captured test file, new and pre-existing, and write them with the test identifiers to `specs/<ticket-key>/characterization.md`. The review skills compare against these hashes.
7. **Gap mapping (`gap-check` only).** Map each captured behaviour to an acceptance criterion. Behaviour with no matching criterion is a *for information* finding; ask the engineer to classify it as **incidental** or as a **missing criterion** to raise with product. Record each classification as confirmed paraphrase; a missing criterion is raised as a Jira comment for a human, never written into the ticket.
8. Record via `jira-worklog` (`step=characterization`, `outcome=pass` where nothing is outstanding, otherwise `gaps-found`) with the test identifiers, file hashes and, in `gap-check` mode, the classifications.

## Execution policy

Per-build test runs exclude the `Characterization` category. Before a pull request, the characterization tests for the affected areas run on the branch. The full category runs on a schedule. Characterization tests are never removed once the change is stable; a periodic review by the project lead may promote a small number to functional tests.

## Outputs

- New tagged test files in the confirmed test locations. The engineer commits them; this skill does not commit or stage.
- `specs/<ticket-key>/characterization.md` — test identifiers, file paths, SHA-256 hashes, declined proposals and, in `gap-check` mode, the criterion mapping.
- A `step=characterization` Jira comment.

## Output Template

```text
Generated: <date>
Skill: characterization-capture
Skill-Version: <version>
Ticket: <ticket-key>
Mode: <baseline | gap-check>
Base-Commit: <sha>
Engineer: <engineer identity>

# Characterization — <ticket-key>

## Captured Tests
| Test id | File | SHA-256 | New or existing |
|---|---|---|---|

## Declined Proposals
- <entry point> — <engineer's reason>

## Criterion Mapping            (gap-check only)
| Behaviour | Criterion | Classification |
|---|---|---|
```

Omit any section with no content.

## Edge Cases

| Situation | Behaviour |
|---|---|
| Behaviour depends on time, randomness or external services | Propose a test only where the dependency can be fixed or faked through an existing seam. Otherwise record the entry point as uncovered with the reason; never add a seam to production code. |
| An entry point is non-deterministic in output order or formatting | Assert on the stable properties only, and say which were left out. |
| The framework is not in the tagging table | Ask the engineer for the category mechanism, and record it in `characterization.md`. |
| Coverage is already sufficient | Hash the existing tests and record them; no new tests are proposed. |
| A recorded test is later edited by the change | Not handled here: `refactor-review` and `reengineering-review` report the hash difference. |
