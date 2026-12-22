---
name: data-modelling
description: Design, review, and evolve conceptual, logical, and physical data models, including entities, relationships, constraints, normalization, denormalization, identifiers, lifecycle, retention, and data ownership.
---

# Data Modelling

## Purpose

Create data models that preserve meaning, integrity, and usability across application, analytics, and operational systems.

## Use When

- Designing entities, relationships, schemas, events, or analytical models.
- Reviewing data ownership, lifecycle, retention, identifiers, or reference data.
- Translating product requirements into database, API, or event data structures.
- Resolving data duplication, ambiguity, normalization, or reporting problems.

## Inputs

- Business concepts, workflows, invariants, and reporting needs
- Existing schemas, APIs, events, files, and data dictionaries
- Volume, retention, privacy, consistency, and query requirements
- System boundaries and ownership constraints

## Process

1. Identify core entities, relationships, identities, and lifecycle states.
2. Separate conceptual meaning from physical storage decisions.
3. Define ownership, source of truth, cardinality, constraints, and allowed state transitions.
4. Model data needed for operational workflows before optimizing for reporting.
5. Normalize for integrity, then denormalize only for justified read, scale, or integration needs.
6. Include retention, deletion, privacy, auditability, and migration implications.
7. Validate the model against representative queries, edge cases, and downstream consumers.

## Outputs

- Conceptual, logical, or physical data model
- Entity and relationship definitions
- Constraints, ownership, and lifecycle notes
- Migration, compatibility, and data quality risks

## Documentation

- [PostgreSQL documentation](https://www.postgresql.org/docs/)
- [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
- [NIST Privacy Framework](https://www.nist.gov/privacy-framework)
