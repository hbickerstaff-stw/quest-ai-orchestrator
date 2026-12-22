---
name: database-documentation
description: Document database structure per connection from ORM models and migrations, never mixing databases in one file, and capture expected table growth from the developer.
workflow: application-documentation
---

# Database Documentation

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Document database structure per connection, derived from ORM models. Each database connection is documented separately and never mixed into one file.

## Inputs

- EF Core model snapshot files and `DbContext` and entity classes.
- Migration files, read for index provenance only and not replayed.
- Connection string configuration.
- `application-description.md`, for context on expected scale and role.

## Detection Logic

1. Enumerate every distinct `DbContext` or equivalent in the solution. Each is treated as a separate database connection unless two contexts are confirmed, via connection string inspection, to point at the same physical database.
2. Per context:
   - Parse the model snapshot for tables, columns with types and nullability, and relationships including foreign keys and navigation properties.
   - Parse index definitions from the snapshot `HasIndex` calls. For each index, search the migration files for the migration that introduced it, matching by index name, and record that migration's filename and timestamp.
   - Scan for anything outside vanilla ORM usage: raw SQL via `FromSqlRaw` or `ExecuteSqlRaw`, stored procedure calls, `HasCheckConstraint`, and custom SQL in migrations via `migrationBuilder.Sql`.
3. Identify the database provider from the connection string or the provider registration call such as `UseNpgsql` or `UseSqlServer`. If the provider is not a standard relational database, for example a Cosmos provider, or a driver used outside the ORM entirely such as a MongoDB driver package reference, flag it as non-standard.
4. If more than one database connection is found, this is itself a flag requiring justification, independent of whether either database is non-standard.

## Developer Questions

- Non-standard database detected: *"This application uses `<technology>` for `<DbContext/connection>`, which isn't one of our standard relational databases. What's the reasoning for this choice?"*

- Multiple database connections detected: *"This application connects to more than one database (`<list>`). Can you explain why, and confirm which is primary?"*

- Per index where provenance or rationale is not obvious from naming, meaning not a primary-key or foreign-key derived index: *"I found an index `<index-name>` on `<table>.<columns>`, introduced in migration `<migration>`. What's it for?"*

- Asked once per database connection, covering every table in it: *"Of the tables in `<connection-name>`, which — if any — are likely to grow large? For this, 'large' means at least 1 million records."*

Expected row counts are not derivable from schema, since growth depends on business factors rather than structure, so this must come from the developer. Per the ambiguity convention, an answer such as "probably the big ones" is not sufficient. Press for specific named tables, or an explicit confirmation that none are expected to reach that scale.

## Output Template

One set per database connection, under `<resolved-root>/database/<connection-name>/`.

### definitions.md

```
Generated: <date>
Skill: database-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <Connection Name> — Data Definitions

## Provider
<e.g. PostgreSQL via Npgsql>

## Tables
### <TableName>
| Column | Type | Nullable | Notes |
|---|---|---|---|

Relationships:
- <TableName>.<FK column> → <OtherTable>.<PK column>

## Expected Table Growth (developer-provided)
| Table | Expected to reach 1M+ records | Notes |
|---|---|---|
| <TableName> | Yes/No | <developer response, e.g. expected timeframe or driver of growth> |
```

### indexes.md

```
Generated: <date>
Skill: database-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <Connection Name> — Indexes

## <IndexName>
- Table/Columns: <table>(<columns>)
- Introduced in migration: <migration file/date>
- Justification: <developer response, or "Standard PK/FK index — no separate justification required">
```

### particularities.md

Written only if non-vanilla ORM usage is found. This file is genuinely optional and is the one documented exception to the no-findings-still-writes-a-file convention.

```
Generated: <date>
Skill: database-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <Connection Name> — Schema Particularities

## Raw SQL / Stored Procedures / Constraints
<location, content, and purpose>
```

### Non-standard and multi-database justifications

Recorded in `definitions.md` under a `## Justification` heading for the relevant connection.

## Acceptance Criteria

- No file mixes two different database contexts.
- Every index has either a migration reference or an explicit note that it predates available migration history.
- Non-standard databases and multi-database setups are never documented without a captured justification, or an explicit `STATUS: awaiting developer response`.
- Every table in `definitions.md` has an explicit Yes or No large-table classification, never left blank. "No" is a valid recordable answer requiring no follow-up, but every table must be asked about rather than only those that appear obviously large.
- The particularities file is omitted entirely when nothing non-vanilla is found, rather than written with "None".
- The master index is updated with links to each connection's files.

## Edge Cases

- **No ORM in use**, with data access through raw SQL or a micro-ORM. Document tables from migration files or schema definitions where available, and record that the model is not ORM-derived so a reader knows the inventory may be incomplete.
- **No model snapshot exists**, for example where migrations were never used. Derive the model from entity classes and configuration, and record that index provenance is unavailable.
- **An index exists in the snapshot with no matching migration**, typically because it predates the available migration history or was applied manually. Record it explicitly as predating available history rather than leaving the provenance blank.
- **Two contexts pointing at the same physical database.** Confirm via connection string inspection, document as a single connection, and record that two contexts address it.
- **A context whose connection string is supplied only at runtime**, so the provider cannot be confirmed statically. Record the provider as inferred from the registration call and note that the target database is not determinable from the repository.
- **Database schema managed entirely outside the application**, for example by a DBA team or a separate migration tool. Document what the application expects, and record that the application is not the source of truth for the schema.
- **A very large number of tables** making per-table growth questions impractical as individual prompts. Group the question by logical area while still ensuring every table receives an explicit Yes or No, rather than asking about only a subset.
- **A shared database also written to by another application.** Record this, as it materially affects the multi-tenancy and performance skills, and flag it for justification.

## Frequency

Re-run as the schema evolves. Reasonably frequent and cheap relative to the structural analysis skills.
