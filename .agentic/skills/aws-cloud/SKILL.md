---
name: aws-cloud
description: Work with Amazon Web Services cloud architecture, services, IAM, networking, compute, storage, databases, observability, deployment, cost, and operational troubleshooting.
---

# AWS Cloud

## Purpose

Design, implement, operate, and troubleshoot workloads on Amazon Web Services using official AWS documentation as the primary reference.

## Use When

- Designing or reviewing AWS architecture.
- Working with AWS IAM, networking, compute, storage, databases, serverless, containers, observability, or deployment workflows.
- Diagnosing AWS service behavior, permissions, quotas, costs, or operational failures.
- Selecting AWS services or comparing AWS implementation patterns.

## Inputs

- AWS account, region, and environment context
- Service names and resource identifiers
- Architecture, infrastructure-as-code, logs, metrics, traces, policies, or error messages
- Security, compliance, availability, latency, and cost constraints

## Process

1. Identify the workload goal, account boundary, region, and affected AWS services.
2. Use the AWS `llms.txt` index to locate current service documentation before relying on memory.
3. Check IAM permissions, region availability, quotas, networking, service limits, and resource state.
4. Prefer least privilege, managed services, explicit infrastructure definitions, and reversible changes.
5. Validate changes with plan, dry-run, test environment, or read-only inspection when possible.
6. Record assumptions, verification steps, and residual operational risk.

## Outputs

- AWS implementation or troubleshooting plan
- Service-specific documentation links
- IAM, networking, deployment, and rollback considerations
- Verification evidence and remaining risks

## Documentation

- [AWS documentation llms.txt](https://docs.aws.amazon.com/llms.txt)
- [AWS documentation llms-full.txt](https://docs.aws.amazon.com/llms-full.txt)
- [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
- [AWS IAM documentation](https://docs.aws.amazon.com/IAM/latest/UserGuide/)
- [AWS CLI command reference](https://docs.aws.amazon.com/cli/latest/reference/)
