---
name: github-actions-automation
description: Create, modify, review, and troubleshoot GitHub Actions workflows and GitHub-based automations for CI, release, deployment, repository maintenance, issue workflows, scheduled jobs, and reusable automation.
---

# GitHub Actions Automation

## Purpose

Build reliable GitHub Actions workflows and repository automations that are maintainable, secure, and easy to diagnose.

## Use When

- Creating or changing `.github/workflows/*.yml` or `.yaml` files.
- Automating CI, tests, builds, releases, deployments, labels, issues, pull requests, scheduled tasks, or repository maintenance.
- Creating reusable workflows, composite actions, JavaScript actions, or Docker actions.
- Debugging failed, skipped, duplicated, slow, or unsafe workflow runs.

## Inputs

- Repository language, package manager, build system, and test commands
- Workflow trigger requirements
- Required permissions, secrets, variables, environments, and protected branches
- Runner requirements, caching needs, artifacts, and deployment targets
- Existing workflow files, logs, and failure messages

## Process

1. Identify the automation goal, event trigger, affected branches, and required repository permissions.
2. Choose the simplest maintainable form: workflow job, reusable workflow, composite action, JavaScript action, or Docker action.
3. Define explicit `permissions` for `GITHUB_TOKEN`; avoid broad defaults.
4. Pin third-party actions to trusted versions or commit SHAs when appropriate for the risk profile.
5. Use clear job names, dependency ordering, caching, artifacts, concurrency, and timeouts where they reduce failure or cost.
6. Treat pull requests from forks, `pull_request_target`, secrets, and untrusted inputs as high-risk.
7. Validate YAML syntax, trigger behavior, permissions, and expected logs before considering the automation complete.

## Outputs

- Workflow, reusable workflow, or action definition
- Trigger and permission explanation
- Secrets, variables, and environment requirements
- Failure-mode and troubleshooting notes
- Verification steps for workflow behavior

## Documentation

- [GitHub Actions documentation](https://docs.github.com/en/actions)
- [Writing workflows](https://docs.github.com/en/actions/how-tos/write-workflows)
- [Workflow syntax reference](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
- [Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)
- [Secure use reference](https://docs.github.com/en/actions/reference/security/secure-use)
- [Reusing workflow configurations](https://docs.github.com/en/actions/reference/workflows-and-actions/reusable-workflows)
- [Metadata syntax for GitHub Actions](https://docs.github.com/en/actions/reference/workflows-and-actions/metadata-syntax)
