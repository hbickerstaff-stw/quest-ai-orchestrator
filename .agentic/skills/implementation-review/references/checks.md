# Checks

Detection is heuristic. Read the relevant code and use judgement. False positives are expected and are handled by the `withdrawn` outcome. Where a check depends on the project's conventions, use the documentation skill's output to tell "unusual for this codebase" from "normal here". Path patterns and thresholds come from `config.yaml`.

## C1 — Acceptance criteria to tests (R-T1)

- For each acceptance criterion, find tests in the change set (new or modified files matching `tests.patterns`) that exercise it. Match on test names, descriptions, assertions and the code paths they call.
- Propose a mapping table: criterion → test(s) → `covered` / `partially covered` / `not covered`. The engineer confirms or corrects it; the confirmed mapping is recorded.
- Existing, unchanged tests count where the engineer identifies them and the agent confirms they exercise the criterion.
- Each `not covered` or `partially covered` criterion is **needs discussion**. Acceptable answers: covered by a named test elsewhere, or by QA/manual testing with a reason automated testing isn't practical.
- New tests that don't trace to any criterion are **for information**.

## C2 — Tested functionality looks unusual (R-P1 and all others)

- For code paths exercised by the C1 tests, look for anything unusual relative to existing patterns: unexpected dependencies, unusual control flow, reflection or dynamic dispatch, swallowed exceptions, bypassed abstractions, duplicated logic that exists elsewhere.
- **Needs discussion**; cite the existing pattern being departed from where one is known.

## C3 — Business logic in the repository layer (R-L1)

- Repository-layer files are those matching `layers.repository`.
- Flag: conditional behaviour on business values, calculations, business-rule validation, calls to other services, orchestration of several operations with business meaning, status transitions.
- Do not flag: query construction, mapping between database and domain models, pagination, filtering expressed as query parameters, transaction handling.

## C4 — Separation of concerns (R-L2)

- Flag new or changed services or repositories that appear to handle more than one concept: a repository reading/writing unrelated aggregates or tables, a service depending on more than `separation_of_concerns.max_unrelated_repository_dependencies` repositories of unrelated concepts, or a class name that no longer describes what it does.

## C5 — CQRS read/write separation (R-L3)

- First determine whether the project uses CQRS or CQRS-lite: MediatR command/query handlers, `Commands`/`Queries` folders, separate read and write models, or the documentation output says so.
- If it does not, report **not applicable**.
- If it does, flag any repository in the change used for both reads and writes, and any query handler that writes, or command handler that reads through the read-side repository for decision-making.

## C6 — Database migrations and schema (R-D1 to R-D6)

- Identify new migrations matching `migrations.patterns` (EF Core and SQL).
- For each: new columns used in filters, joins or sorting in the change without a supporting index, including composite indexes where queries filter on several columns (R-D1); new JSONB columns (R-D2); foreign keys without an index (R-D3); alterations likely to lock large tables; data backfills in the same migration as schema changes.
- Flag reporting-style queries (aggregations across many rows) against transactional tables (R-D4), and new or widened transaction scopes (R-D5).
- **New tables (R-D6).** List every table created: EF Core `migrationBuilder.CreateTable`, SQL `CREATE TABLE`, or a new `DbSet<>`/entity configuration that produces one. For each, look for a recorded approval — an `Approved schema` entry in `task-analysis.md`, or a `step=speckit:schema-approval` comment on the ticket — and compare name, columns and types, nullability, keys, foreign keys and indexes. A table with no approval, or one that departs from its approved design, is **needs discussion**. Handle it per *Schema approval* in `SKILL.md`: present the design as implemented and ask for explicit approval.

## C7 — Redis usage (R-C1 to R-C3)

- Flag writes without a TTL, or with a TTL whose value isn't obviously justified (R-C1); reads where a Redis failure would break the operation rather than degrade it (R-C2); Redis as the only store for data that must survive (R-C3).

## C8 — Design patterns (R-P1)

- Flag patterns introduced by the change (factory, strategy, repository, decorator, mediator, etc.) that are new to this codebase per the documentation output, or that add indirection with a single implementation and no stated reason.

## C9 — Commit scope (R-G1)

- For each commit, count files changed excluding `commit_scope.exclude` (and formatted-only changes where detectable).
- Flag commits over `commit_scope.max_files_per_commit` (default 24) as **needs discussion**. Acceptable reasons include a new project or service scaffold, a mechanical rename, or a dependency upgrade.
- Also flag commits that appear to cover more than one piece of work: several ticket keys in the message, or changes in clearly unrelated areas.

## C10 — Growth and hot path (R-F1)

- Determine whether the change touches the respondent completion path, using `hot_path.services`. Treat the list purely as configuration; never derive or extend it.
- Flag worse-than-linear work over collections that can grow (nested loops over the same or related collections, repeated lookups inside loops), loop-invariant work inside loops, and repeated materialisation of expensive objects or queries.
- On the hot path, findings are **needs discussion**; elsewhere, only where the collection can plausibly grow large.

## C11 — Event consumers (R-E1)

- For events published or changed, flag where consumers aren't identifiable from the change, the ticket or `task-analysis.md`, or where the payload changes in a non-backward-compatible way.
- Ask the engineer to **name** each consumer and what it needs. A general statement is not accepted. The named-item format is the Atlas extension point; add no Atlas code.

## C12 — Consistency with task analysis

- Where `task-analysis.md` exists, flag places where the implementation departs from decisions recorded there (for example, "no new infrastructure" recorded and the change adds a queue). Departures can be entirely reasonable; the question is what changed.

## C13 — .NET conventions (R-N1 to R-N5)

- Runs only when the repository contains a `*.csproj` or `*.sln` file and `.agentic/agents/dotnet-expert.md` is installed; otherwise report **not applicable**.
- Read `dotnet-expert` and its skills (`csharp-expert`, `dotnet-library`, `dotnet-nuget-ef-testing`) and apply them directly; on Visual Studio Professional do not delegate to a sub agent.
- Flag: a `ProjectReference` against the layer direction, such as `Repository` referencing `Domains` or `Glue` (R-N1); expected failures signalled other than by `ServiceCore*` exceptions with a catalogue error code, including result types, `null` or `TryGet` patterns (R-N2); repositories or services that build or register their own dependencies, custom factories or service locators replacing standard DI registration (R-N3); new `sealed`, `internal` or `record` types without a stated reason (R-N4); a new package, test framework or mocking library duplicating an existing capability, or a package change without `dotnet-package-vulnerability-audit` (R-N5).
- Cite the `dotnet-expert` rule and, where useful, the equivalent sample-orchestration file. Each finding is **needs discussion**.

## C14 — Change summary

- Flag where `<docs>/changes/<epic-key>/<ticket-key>.md` (or `<docs>/changes/<ticket-key>.md` with no epic) is missing, where the ticket has no `step=change-summary` comment, or where the ticket or epic summary exceeds the line limits in `change-summary`.
- Flag where the epic summary's `Tickets` table omits this ticket.
- Each finding is **needs discussion**.
