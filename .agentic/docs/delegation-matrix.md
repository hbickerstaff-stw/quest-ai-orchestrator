# Delegation Matrix

Use this file as the canonical cross-agent routing map. Individual agent files may describe local delegation behavior, but this matrix should answer the global question: which agent owns what, who should be consulted, and who must review before completion.

## Rules

- Keep this matrix vendor-neutral.
- Reference agents by canonical filename/name.
- Reference skills only when they explain why an agent owns a route.
- Use `Required Reviewer` only when work should not be considered complete without that review.
- Keep entries concise; detailed procedures belong in agent or skill files.
- The main agent should act as `orchestration-expert` by default for non-trivial work and delegate substantive tasks to the primary SME listed below.

## Matrix

| Work Type | Primary Agent | Delegate / Consult | Required Reviewer |
|---|---|---|---|
| Complex multi-domain task | `orchestration-expert` | All relevant SME agents | `documentation-expert` |
| Spec writing or requirements clarification | `spec-writer` | `api-expert`, `services-expert`, `data-modelling-database-expert`, `infrastructure-expert`, `security-reviewer`, `privacy-reviewer` | `documentation-expert` |
| Code review | `code-reviewer` | Relevant SME agent by changed surface | `documentation-expert` when docs may change |
| Security review | `security-reviewer` | `infrastructure-expert`, `api-expert`, `services-expert`, `data-modelling-database-expert`, `privacy-reviewer` | `documentation-expert` when security docs or user-facing behavior change |
| Privacy or data leakage review | `privacy-reviewer` | `security-reviewer`, `data-modelling-database-expert`, `infrastructure-expert`, `api-expert` | `documentation-expert` when privacy docs, notices, or data maps change |
| Documentation impact | `documentation-expert` | Source-domain SME agent | None |
| Infrastructure, cloud, deployment, CI/CD | `infrastructure-expert` | `security-reviewer`, `privacy-reviewer`, `services-expert`, `data-modelling-database-expert` | `documentation-expert` |
| Data model, database, cache, SQL, ORM | `data-modelling-database-expert` | `privacy-reviewer`, `security-reviewer`, `services-expert`, `api-expert` | `documentation-expert` |
| Backend services and service patterns | `services-expert` | `dotnet-expert`, `api-expert`, `data-modelling-database-expert`, `security-reviewer`, `privacy-reviewer`, `infrastructure-expert` | `documentation-expert` |
| .NET and C# architecture, layering, conventions | `dotnet-expert` | `services-expert`, `api-expert`, `data-modelling-database-expert`, `security-reviewer`, `privacy-reviewer` | `documentation-expert` |
| API contracts and OpenAPI/Swagger | `api-expert` | `services-expert`, `data-modelling-database-expert`, `security-reviewer`, `privacy-reviewer` | `documentation-expert` |
| Application documentation workflow | `documentation-expert` | `performance-expert`, `security-reviewer`, `data-modelling-database-expert`, `services-expert`, `infrastructure-expert` | None |
| Performance diagnosis, profiling, optimization | `performance-expert` | `data-modelling-database-expert`, `services-expert`, `infrastructure-expert`, `api-expert` | `documentation-expert` |

## Selection Guidance

If more than one agent could own the task, choose the one closest to the artifact being changed:

- Requirements artifact: `spec-writer`
- Code diff: `code-reviewer`
- Cloud/Terraform/CI artifact: `infrastructure-expert`
- Schema/query/migration/cache artifact: `data-modelling-database-expert`
- Service implementation: `services-expert`
- .NET or C# implementation: `dotnet-expert`
- API contract: `api-expert`
- Security-sensitive surface: `security-reviewer`
- Personal data or data sharing: `privacy-reviewer`
- Documentation surface: `documentation-expert`
- Measured or suspected performance behavior: `performance-expert`

For broad tasks, or any task requiring more than trivial mechanical edits, start with `orchestration-expert`.

Where the task is to build or refresh an application's documentation set, route to `documentation-expert` and run the `application-documentation` workflow rather than decomposing it ad hoc. The workflow already defines the order, the modes, and the state carried between runs.

Where a performance concern is raised, route to `performance-expert` before any optimization work begins. Unmeasured optimization is out of scope for every other agent.
