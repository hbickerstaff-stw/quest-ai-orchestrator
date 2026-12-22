---
name: postgres
description: Design, operate, tune, troubleshoot, and migrate PostgreSQL databases, including schemas, indexes, constraints, transactions, query plans, extensions, backups, replication, roles, and security.
---

# Postgres

## Purpose

Use PostgreSQL safely and effectively for transactional, analytical, and operational workloads.

## Use When

- Designing or modifying PostgreSQL schemas, indexes, constraints, views, functions, or migrations.
- Debugging query performance, locks, deadlocks, replication lag, connection issues, or storage growth.
- Reviewing backup, restore, roles, privileges, extensions, or production configuration.
- Selecting PostgreSQL features for JSON, full text search, partitioning, or concurrency.

## Inputs

- PostgreSQL version and deployment model
- Schema, query plans, table sizes, indexes, constraints, and statistics
- Workload, connection, replication, backup, and retention requirements
- Logs, metrics, slow queries, and migration plans

## Process

1. Confirm PostgreSQL version and feature availability.
2. Inspect schema constraints, indexes, query plans, and row estimates before changing performance-sensitive code.
3. Use migrations that are reversible or phased when production data is involved.
4. Treat locks, long transactions, connection pooling, and vacuum behavior as operational risks.
5. Apply least privilege for roles and credentials.
6. Validate backup, restore, and rollback paths for critical changes.

## Outputs

- PostgreSQL schema, query, migration, or configuration guidance
- Performance and operational risk notes
- Backup, restore, and rollback considerations
- Verification steps

## Documentation

- [PostgreSQL documentation](https://www.postgresql.org/docs/)
- [PostgreSQL current manual](https://www.postgresql.org/docs/current/)
- [PostgreSQL EXPLAIN](https://www.postgresql.org/docs/current/using-explain.html)
