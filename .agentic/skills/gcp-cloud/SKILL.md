---
name: gcp-cloud
description: Work with Google Cloud Platform cloud architecture, services, IAM, networking, compute, storage, databases, observability, deployment, cost, and operational troubleshooting.
---

# GCP Cloud

## Purpose

Design, implement, operate, and troubleshoot workloads on Google Cloud Platform using official Google Cloud documentation as the primary reference.

## Use When

- Designing or reviewing Google Cloud architecture.
- Working with Google Cloud IAM, networking, compute, storage, databases, serverless, containers, observability, or deployment workflows.
- Diagnosing Google Cloud service behavior, permissions, quotas, costs, or operational failures.
- Selecting Google Cloud services or comparing Google Cloud implementation patterns.

## Inputs

- Google Cloud organization, folder, project, region, and environment context
- Service names and resource identifiers
- Architecture, infrastructure-as-code, logs, metrics, traces, policies, or error messages
- Security, compliance, availability, latency, and cost constraints

## Process

1. Identify the workload goal, resource hierarchy, project boundary, region, and affected Google Cloud services.
2. Use official Google Cloud documentation to confirm current service behavior before relying on memory.
3. Check IAM permissions, organization policies, region availability, quotas, networking, service limits, and resource state.
4. Prefer least privilege, managed services, explicit infrastructure definitions, and reversible changes.
5. Validate changes with plan, dry-run, test environment, or read-only inspection when possible.
6. Record assumptions, verification steps, and residual operational risk.

## Outputs

- Google Cloud implementation or troubleshooting plan
- Service-specific documentation links
- IAM, networking, deployment, and rollback considerations
- Verification evidence and remaining risks

## Documentation

- [Google Cloud documentation](https://cloud.google.com/docs)
- [Google Cloud architecture framework](https://cloud.google.com/architecture/framework)
- [Google Cloud IAM documentation](https://cloud.google.com/iam/docs)
- [Google Cloud CLI documentation](https://cloud.google.com/sdk/gcloud)
- [Google Cloud quotas documentation](https://cloud.google.com/docs/quotas)
