# Architecture Rules

**Status of every rule: draft, pending review by leads and architects.** These rules currently exist only as shared understanding; this file is their first written form. When formal architecture documentation exists, each rule should cite it rather than restate it, and this file becomes a pointer plus the detection guidance.

In v0.1, approvals are recorded as stated by the engineer; they are not verified. R-D6 is the exception in kind rather than in verification: the approver is the engineer themselves, and approval must be explicit.

| ID | Rule | Rationale | Exception route | Approver | Status |
|---|---|---|---|---|---|
| R-T1 | Every acceptance criterion is exercised by at least one test, or has an explained alternative. | Criteria that aren't tested aren't known to be met. | QA/manual testing with a stated reason. | None | Draft |
| R-L1 | No business logic in the repository layer. | Keeps business rules testable and changeable independently of data access. | Only where advanced database features are genuinely required (e.g. complex set operations, database-specific functions for performance). | Named lead or architect | Draft |
| R-L2 | Each service and repository deals with a single concept. | Keeps change local and responsibilities clear. | Stated reason. | None | Draft |
| R-L3 | In CQRS / CQRS-lite projects, reads and writes go through separate repositories. | Preserves the separation the project chose; mixing them erodes it. | Agreed exception. | Lead or architect | Draft |
| R-D1 | New queryable columns and new query patterns have supporting indexes, including composite indexes where appropriate. | Missing indexes are a common cause of performance problems at scale. | Stated reason (e.g. small, bounded table). | None | Draft |
| R-D2 | New JSONB columns are justified. | JSONB can be a performance risk at scale and hides schema. | Stated reason. | None | Draft |
| R-D3 | Foreign keys are indexed. | PostgreSQL does not index them automatically; joins and deletes suffer. | Stated reason. | None | Draft |
| R-D4 | Reporting-style queries don't run against transactional tables. | Reporting belongs on the ETL path, away from the transactional workload. | Agreed exception. | Lead or architect | Draft |
| R-D5 | Transaction scopes are as narrow as possible. | Wide transactions increase lock contention. | Stated reason. | None | Draft |
| R-D6 | Every new table's schema design has been explicitly approved by the engineer, and the implementation matches the approved design. | Tables are long-lived and shared; a design nobody consciously approved is expensive to change once data is in it. | None; the design must be explicitly approved as implemented, or changed. | The engineer, by explicit statement | Draft |
| R-C1 | Every Redis write has a TTL, and its value has a reason. | Unbounded keys accumulate and change Redis's role. | Stated reason. | None | Draft |
| R-C2 | A Redis failure degrades behaviour rather than breaking it. | Redis should never be a hard data dependency. | Agreed exception. | Lead or architect | Draft |
| R-C3 | Redis is not used as the system of record. | Avoids Redis drifting into being a database. | Agreed exception. | Lead or architect | Draft |
| R-P1 | Design patterns are appropriate to the problem and consistent with the codebase. | Unnecessary or unfamiliar patterns add cost for every future reader. | Stated reason. | None | Draft |
| R-G1 | Each commit covers one coherent piece of work, generally no more than ~24 files. | Focused commits are easier to review, revert and understand. | Stated reason (e.g. project scaffold, mechanical rename). Acceptable early in a project; should not be the norm. | None | Draft |
| R-F1 | No worse-than-linear growth on large or growing collections, especially on the respondent completion path. | The completion path is the hottest in the system. | Stated reason with bounds on size. | None | Draft |
| R-E1 | Consumers of published or changed events are known and accounted for. | Event changes break consumers silently. | None; the consumers must be named. | None | Draft |
| R-N1 | .NET project references follow Glue -> Domains -> Repository -> Models -> Shared; nothing references upward. | Upward references couple data access to business logic. | Agreed exception. | Lead or architect | Draft |
| R-N2 | Expected failures use `ServiceCore*` exceptions with error-catalogue codes. | One error model keeps API responses and handling consistent. | Stated reason. | None | Draft |
| R-N3 | Dependencies are registered centrally with standard .NET DI; no self-wiring, custom factories or service locators. | Hidden construction defeats configuration, lifetimes and testing. | Agreed exception. | Lead or architect | Draft |
| R-N4 | New classes are public and unsealed unless there is a stated reason. | Matches the exemplar and keeps types mockable and extendable. | Stated reason. | None | Draft |
| R-N5 | No package duplicating an existing capability; every package change is audited. | Parallel libraries fragment the codebase and add supply-chain risk. | Agreed exception. | Lead or architect | Draft |

C12 (consistency with task analysis) has no rule ID of its own; its findings use `rule=C12`.
