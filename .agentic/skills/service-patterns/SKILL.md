---
name: service-patterns
description: Design, review, and evolve service architecture patterns, including boundaries, APIs, events, retries, idempotency, transactions, sagas, queues, orchestration, observability, resilience, and deployment concerns.
---

# Service Patterns

## Purpose

Design services with clear boundaries, reliable communication, and predictable failure behavior.

## Use When

- Designing or reviewing service boundaries, APIs, jobs, workers, events, or integrations.
- Handling retries, idempotency, deduplication, sagas, outbox/inbox, queues, or distributed transactions.
- Debugging service reliability, observability, latency, or deployment coupling.
- Choosing between monolith, modular monolith, microservices, or event-driven patterns.

## Inputs

- Business capabilities, ownership boundaries, and data ownership
- Communication patterns, APIs, events, queues, and dependencies
- Latency, availability, consistency, observability, and operational requirements

## Process

1. Start from business capability and data ownership boundaries.
2. Define service contracts, failure modes, retries, idempotency, and timeout behavior.
3. Avoid distributed transactions unless requirements justify complexity.
4. Use events and queues intentionally, with ordering, replay, and poison message handling defined.
5. Add observability for cross-service flows.
6. Validate architecture against deployment, scaling, and operational scenarios.

## Outputs

- Service architecture guidance
- Boundary and contract notes
- Resilience and failure-mode design
- Observability and operational recommendations

## Documentation

- [Martin Fowler: Microservices](https://martinfowler.com/articles/microservices.html)
- [Microsoft cloud design patterns](https://learn.microsoft.com/en-us/azure/architecture/patterns/)
- [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
