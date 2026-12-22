---
name: orm
description: Design, review, and troubleshoot object-relational mapping usage, including entities, repositories, migrations, transactions, lazy/eager loading, query generation, performance, N+1 queries, and data integrity.
---

# ORM

## Purpose

Use ORMs without losing control of data integrity, query behavior, migrations, and performance.

## Use When

- Designing or reviewing entity models, repositories, migrations, or data access layers.
- Debugging generated SQL, N+1 queries, transaction behavior, or lazy loading issues.
- Comparing direct SQL with ORM abstractions.
- Working with ORM tools such as Prisma, TypeORM, Doctrine, Entity Framework, Hibernate, or SQLAlchemy.

## Inputs

- ORM framework and version
- Entity models, mappings, migrations, repositories, and generated SQL
- Database schema, indexes, constraints, and transaction requirements
- Performance metrics and query plans

## Process

1. Confirm ORM framework, database, and migration conventions.
2. Model relationships and constraints in both ORM and database where appropriate.
3. Inspect generated SQL for performance-sensitive operations.
4. Watch for N+1 queries, excessive eager loading, hidden transactions, and unsafe cascades.
5. Keep migrations reviewable and compatible with production data.
6. Use direct SQL when ORM abstraction hides important database behavior.

## Outputs

- ORM model or data access guidance
- Migration and transaction notes
- Generated SQL/performance review
- Data integrity risks

## Documentation

- [Prisma documentation](https://www.prisma.io/docs)
- [TypeORM documentation](https://typeorm.io/)
- [Entity Framework Core documentation](https://learn.microsoft.com/en-us/ef/core/)
- [Doctrine ORM documentation](https://www.doctrine-project.org/projects/orm.html)
