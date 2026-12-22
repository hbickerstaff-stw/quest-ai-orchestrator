---
name: terraform
description: Design, review, write, plan, and troubleshoot Terraform infrastructure as code, including providers, modules, state, variables, outputs, resources, drift, imports, workspaces, and CI/CD workflows.
---

# Terraform

## Purpose

Manage infrastructure changes through explicit, reviewable, repeatable Terraform configuration.

## Use When

- Creating or modifying Terraform modules, resources, variables, outputs, providers, or backend configuration.
- Reviewing Terraform plans for risk, drift, replacement, or security impact.
- Debugging state, imports, provider versions, remote backends, or CI plan/apply failures.
- Designing reusable infrastructure modules.

## Inputs

- Terraform version, provider versions, backend, workspace, and target environment
- Configuration files, plan output, state details, and module structure
- Cloud account, region, permissions, and operational constraints

## Process

1. Confirm Terraform and provider versions.
2. Inspect plan output before recommending apply.
3. Treat resource replacement, state movement, imports, and backend changes as high risk.
4. Keep modules cohesive with clear inputs, outputs, and ownership.
5. Avoid hardcoded secrets and broad permissions.
6. Document rollback, drift, and operational impact for production changes.

## Outputs

- Terraform configuration or review
- Plan risk assessment
- State, import, or migration guidance
- Verification and rollback notes

## Documentation

- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [Terraform language documentation](https://developer.hashicorp.com/terraform/language)
- [Terraform CLI documentation](https://developer.hashicorp.com/terraform/cli)
