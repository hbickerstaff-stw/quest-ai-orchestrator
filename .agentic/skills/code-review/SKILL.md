---
name: code-review
description: Review proposed code, configuration, infrastructure, automation, and documentation changes for correctness, regressions, security, maintainability, performance, test coverage, documentation impact, and release risk.
---

# Code Review

## Purpose

Find defects and meaningful risks before changes are accepted, merged, deployed, or released.

## Use When

- Reviewing a pull request, patch, diff, commit range, generated change, or proposed implementation.
- Checking whether a change satisfies requirements and preserves existing behavior.
- Looking for missing tests, stale documentation, security issues, compatibility breaks, or operational risk.
- Comparing implementation against a specification, task list, design, or acceptance criteria.

## Inputs

- Diff, changed files, or proposed implementation
- Requirements, issue, spec, plan, or expected behavior
- Tests, CI results, logs, screenshots, traces, or reproduction steps
- Project conventions, architecture context, and deployment constraints

## Process

1. Understand the intended behavior and changed surface before reviewing details.
2. Inspect correctness, edge cases, error handling, compatibility, and data contracts.
3. Check security boundaries, permissions, secrets, untrusted inputs, and sensitive data handling.
4. Evaluate test coverage for changed behavior, failure modes, and regression risk.
5. Check whether documentation, examples, migration notes, runbooks, or changelogs need updates.
6. Prioritize findings by impact and confidence.
7. Ground findings in specific evidence, preferably file and line references.
8. Separate blocking issues from non-blocking suggestions.
9. State open questions, assumptions, and unverified areas.

## Review Focus

- Correctness and requirements fit
- Regressions and backwards compatibility
- Security and privacy
- Data integrity and concurrency
- Error handling and observability
- Performance and resource usage
- Test quality and CI behavior
- Maintainability and complexity
- Documentation and operational readiness

## Outputs

- Ordered findings by severity
- Suggested remediation
- Missing test or documentation gaps
- Open questions and residual risk
- Explicit no-issue statement when no issues are found

## Documentation

- [Google Engineering Practices: Code Review](https://google.github.io/eng-practices/review/)
- [GitHub pull request documentation](https://docs.github.com/en/pull-requests)
- [Conventional Comments](https://conventionalcomments.org/)
- [OWASP Code Review Guide](https://owasp.org/www-project-code-review-guide/)
