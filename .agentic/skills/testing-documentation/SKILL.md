---
name: testing-documentation
description: Document testing approach and coverage per functional area, distinguishing tests that exist from tests that provide meaningful assurance.
workflow: application-documentation
---

# Testing Documentation

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Document the testing approach and coverage per functional area. The distinction that matters is between tests that exist and tests that provide meaningful assurance, since a high test count over trivial assertions is not coverage.

## Inputs

- Test projects and test files across the repository.
- The functional area files from `functional-area-mapping`, which anchor what coverage is measured against.
- `architecture.md`, for the list of test projects.

## Detection Logic

1. Identify test projects and their frameworks: xUnit, NUnit, MSTest, PHPUnit, Jest, Vitest, or others. Record the framework per project rather than assuming one across the repository.
2. Classify each test by type, using structural signals rather than folder names alone:
   - **Unit**: no external dependencies, mocked collaborators.
   - **Integration**: real database, real HTTP client, test containers, or a shared fixture standing up infrastructure.
   - **End-to-end**: driving the application through its external interface.
   Record the signal used for the classification where it is not obvious, since folder naming is frequently misleading.
3. Map tests to functional areas by tracing which production types they exercise, cross-referenced against the key files recorded in each functional area file. Do not map by test project naming alone.
4. For each functional area, record which entry points and services have test coverage and which do not. An area with no tests at all is a finding to record explicitly, not an omission.
5. Assess assertion quality at a level of detail useful to a reader: identify tests that assert only that a call did not throw, tests with no assertions, and tests asserting only on mock invocation rather than on behaviour or outcome. Record these as observations, not as a score.
6. Record any test infrastructure that materially affects how tests run: test containers, shared fixtures, database seeding, and snapshot or approval test baselines.
7. Record skipped, ignored, or commented-out tests with their location, and their stated reason where one is given in an attribute or comment.

## Developer Questions

- Per functional area with no or minimal coverage: *"`<area>` has `<no tests / N tests covering only <what>>`. Is that intentional — for example, is it covered by testing elsewhere, or considered low risk — or is it a known gap?"*

- Asked once per application: *"Are there parts of this application that are deliberately not unit tested, and if so, why? For example, is anything covered by manual QA, by an external test suite, or considered not worth testing?"*

- Asked once per application: *"Is there any testing for this application that lives outside this repository — a separate automation suite, a QA pack, or load tests — that I wouldn't find here?"*

- Per skipped or ignored test where no reason is recorded in the code: *"The test `<name>` in `<file>` is skipped with no stated reason. Do you know why, and whether it should be restored or removed?"*

Per the ambiguity convention, "we've got decent coverage" is not an acceptable recorded answer. Press for which areas specifically, and whether that is measured or assumed.

## Output Template

Written to `<resolved-root>/testing.md`.

```
Generated: <date>
Skill: testing-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Testing

## Test Projects
| Project | Framework | Test types | Notes |
|---|---|---|---|

<or "No test projects found.">

## Coverage By Functional Area
| Functional area | Unit | Integration | E2E | Notes |
|---|---|---|---|---|
| <area> | Partial | None | None | <what is and isn't covered> |

## Known Gaps
### <functional area>
- Gap: <what is untested>
- Developer position: <verbatim response where it disputes a finding, otherwise confirmed paraphrase, or "STATUS: awaiting developer response">

<or "None identified.">

## Assertion Quality Observations
- <file/test> — <observation, e.g. asserts only that no exception was thrown>

<or "No concerns observed.">

## Test Infrastructure
- <test containers / fixtures / seeding / snapshots, with location>

<or "None.">

## Skipped Or Ignored Tests
| Test | File | Stated reason | Developer response |
|---|---|---|---|

<or "None.">

## Testing Outside This Repository
<confirmed paraphrase of developer response, or "None identified">
```

## Acceptance Criteria

- Every functional area from `functional-area-mapping` appears in the coverage table, including those with no coverage at all.
- Test type classification is based on structural signals, with the signal recorded wherever folder naming would give a different answer.
- No coverage percentage is presented as a proxy for assurance. Observations about assertion quality are recorded as observations, not aggregated into a score.
- Every area with no or minimal coverage has a captured developer position, or an explicit awaiting-response status.
- Both standing questions are asked even where coverage appears comprehensive.
- Skipped and ignored tests are recorded individually, never summarised as a count.

## Edge Cases

- **No test projects exist at all.** Write the file recording this plainly, ask the standing questions, and record the developer's position. This is one of the most valuable outputs this skill produces, not a reason to skip it.
- **Tests exist but do not run**, for example failing to compile or excluded from the build. Record this, since a test that cannot run provides no assurance regardless of what it asserts.
- **A test project covering several applications in a monorepo.** Map its tests to the correct application's functional areas rather than attributing the whole project to one.
- **Tests organised by technical layer rather than functional area**, which is common. Map them to functional areas by the production code they exercise, and note that the organisation differs from the functional structure.
- **Generated or scaffolded tests** with no real assertions. Record them under assertion quality observations rather than counting them as coverage.
- **A functional area listed as outstanding in `outstanding.md`.** Its coverage cannot be meaningfully assessed. Record it as not assessable pending functional area resolution, and cross-reference.
- **Coverage tooling output already exists**, for example a Cobertura or lcov report. It may be cited as supporting evidence, but is not a substitute for the per-area assessment, since it measures lines executed rather than behaviour verified.
- **Frontend and backend tests in one repository.** Record them separately by framework and stack, since their coverage stories are usually independent.

## Frequency

Moderate. Re-run when test projects change materially, or alongside a functional area mapping re-run so the coverage table stays aligned with the current area list.
