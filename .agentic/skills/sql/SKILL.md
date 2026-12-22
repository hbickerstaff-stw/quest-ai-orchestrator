---
name: sql
description: Write, review, optimize, and troubleshoot SQL queries, schemas, constraints, transactions, indexes, migrations, reporting queries, and data quality checks across relational databases.
---

# SQL

## Purpose

Use SQL to retrieve, transform, validate, and protect relational data correctly and efficiently.

## Use When

- Writing or reviewing queries, joins, aggregations, window functions, CTEs, or reports.
- Designing constraints, indexes, transactions, or migrations.
- Debugging wrong results, slow queries, locking, deadlocks, or data quality issues.
- Translating application or analytics needs into relational operations.

## Inputs

- Schema, table sizes, indexes, constraints, and data distribution
- Query text, execution plans, metrics, and expected results
- Transaction and consistency requirements
- Migration and compatibility constraints

## Process

1. Confirm expected result semantics before optimizing syntax.
2. Use explicit joins, predicates, grouping, ordering, and null handling.
3. Check cardinality, duplicate amplification, and filter placement.
4. Inspect execution plans for expensive scans, joins, sorts, and misestimated rows.
5. Design indexes from real predicates, joins, ordering, and selectivity.
6. Treat transactions, locks, isolation levels, and retries as part of correctness.
7. Validate with representative data and edge cases.

## Outputs

- SQL query or schema change
- Execution and indexing notes
- Transaction and migration risks
- Validation checks

## Documentation

- [PostgreSQL SQL documentation](https://www.postgresql.org/docs/current/sql.html)
- [PostgreSQL indexes](https://www.postgresql.org/docs/current/indexes.html)
- [PostgreSQL transactions](https://www.postgresql.org/docs/current/tutorial-transactions.html)
