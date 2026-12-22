---
name: performance-documentation
description: Document performance-relevant characteristics and risks per functional area, triaged by respondent involvement and developer-reported incidents, without asserting unmeasured claims.
workflow: application-documentation
---

# Performance Documentation

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Document performance-relevant characteristics and risks per functional area, so that a later performance investigation starts from an accurate map rather than from scratch.

This skill records what is observable in code and what the developer reports. It does not measure, benchmark, or assert that anything is slow without evidence.

## Inputs

- `application-description.md`, specifically the respondent involvement, general performance, and outage history sections, which drive triage.
- The functional area files, which are the unit of analysis.
- The database `definitions.md` files, specifically the expected table growth section.
- `infrastructure.md` and `external-dependencies.md`, for caching and downstream call context.
- `dependencies.md`, for any known performance-relevant libraries.

## Detection Logic

1. **Triage first.** Order the functional areas by likely performance significance before analysing them, using, in order of weight: respondent involvement as recorded in `application-description.md`, since a respondent-facing path matters more than an internal one; functional areas touching tables the developer flagged as expected to exceed one million records; areas implicated in reported outages or known slow points; and areas making calls to external services. Record the resulting order and the reason for it, so the prioritisation is visible and challengeable rather than implicit.
2. Per functional area, in triage order, examine the traced flow from `functional-area-mapping` and record observable performance-relevant characteristics:
   - **Data access shape**: queries inside loops, lazy-loading-triggered N+1 access, absence of pagination on a collection endpoint, `SELECT *`-equivalent projections of wide entities, and client-side evaluation of what should be a database-side filter.
   - **Query-to-index alignment**: whether the columns filtered and sorted on are covered by the indexes recorded in the database `indexes.md`. Record a filter on an unindexed column against a table flagged as expected to grow large as a specific, named risk.
   - **Synchronous external calls** in a request path, including calls without a timeout configured, and sequential calls that could be concurrent.
   - **Caching**: what is cached, where, with what invalidation, and what is conspicuously not cached on a hot path.
   - **Blocking patterns**: synchronous blocking on asynchronous work, such as `.Result` or `.Wait()`, and thread-blocking inside request handling.
   - **Large payloads**: unbounded collection responses, unbounded file or upload handling, and in-memory buffering of large data.
   - **Background work**: what runs on a schedule or a queue, its frequency, and whether it contends with request-path work.
3. Record every finding against a specific file and line-level location, so it can be verified. A finding without a location is not recordable.
4. Distinguish clearly, in the output, between an observed code characteristic and a developer-reported symptom. These are different classes of evidence and must not be merged into a single confident statement.
5. Cross-check the developer's reported slow points from `application-description.md` against the code findings. Record where they agree, and record where a reported symptom has no corresponding observable cause, since that is itself a useful finding pointing at infrastructure, data volume, or an unexamined path.
6. Record any existing performance instrumentation found: metrics, tracing, APM integration, structured timing logs, or health endpoints exposing timing. Their absence is equally worth recording, since it determines whether a future investigation can be evidence-led.

## Developer Questions

- Per functional area ranked high in triage: *"`<area>` is `<respondent-facing / touching <table> which you flagged as expected to grow past 1M records / implicated in the <incident> you mentioned>`. Are there any known performance characteristics here I should record — expected load, acceptable response times, or anything that's been a problem before?"*

- Per specific finding where the risk depends on real-world usage: *"I found `<finding>` at `<file:line>` in `<area>`. Whether this matters depends on usage — roughly how often is this path hit, and with what volume of data?"*

- Asked once per application: *"Are there any performance requirements or expectations for this application — SLAs, response time targets, throughput expectations — whether formal or informal?"*

- Asked once per application: *"Is there any performance monitoring or alerting on this application today, and if so where would I look at it?"*

- Where a reported symptom has no observable cause in code: *"You mentioned `<symptom>`, but I can't find anything in the code path for `<area>` that would obviously explain it. Is there anything about how this runs in production — data volume, infrastructure, or load — that might account for it?"*

Per the ambiguity convention, "it gets a fair bit of traffic" is not an acceptable recorded answer. Press for an order of magnitude, even an approximate one, since the difference between hundreds and millions of requests changes every conclusion drawn from it.

## Output Template

Written to `<resolved-root>/performance.md`.

```
Generated: <date>
Skill: performance-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Performance

## Triage Order
| Rank | Functional area | Reason |
|---|---|---|
| 1 | <area> | Respondent-facing; touches <table> (flagged 1M+) |

## Performance Requirements (developer-provided)
<confirmed paraphrase of developer response, or "None stated — no formal or informal targets identified">

## Monitoring And Instrumentation
- Existing instrumentation: <metrics / tracing / APM / structured timing / none found>
- Developer-identified monitoring: <confirmed paraphrase of developer response, or "None identified">

## Findings By Functional Area

### <area>
**Usage (developer-provided):** <approximate frequency and data volume, or "unknown - follow-up needed">

**Observed code characteristics**
| Finding | Location | Notes |
|---|---|---|
| <e.g. Query inside loop> | <file:line> | <detail, incl. table and whether indexed> |

**Developer-reported symptoms**
- <confirmed paraphrase, or "None reported">

**Query/index alignment**
- <query description> filters on <columns> — <covered by index <name> | not covered; table flagged 1M+>

<or "No performance-relevant characteristics observed.">

## Reported Symptoms Without An Observed Cause
| Symptom | Area | Developer explanation |
|---|---|---|

<or "None.">

## Open Follow-Ups
- <item> — <who would know / what is unresolved>

<or "None.">
```

## Acceptance Criteria

- Findings are ordered by a recorded triage rationale, not by the order the functional areas happened to be discovered in.
- Every observed finding cites a specific file and line location. A finding without one is not recorded.
- Observed code characteristics and developer-reported symptoms are kept in separate sections and never merged into a single claim.
- Nothing is described as slow, a bottleneck, or a performance problem without either a developer report or a measurement to support it. Observable characteristics are recorded as characteristics and risks, not as confirmed defects.
- Every high-triage area has a recorded usage volume, at least to an order of magnitude, or an explicit `unknown - follow-up needed`.
- Query findings against tables flagged as expected to exceed one million records are cross-referenced to the index documentation, with the alignment stated either way.
- Both standing questions are asked even where no findings are observed.
- The absence of instrumentation is recorded explicitly rather than left blank.

## Edge Cases

- **No functional area mapping exists yet.** This skill cannot be meaningfully scoped. Record that it is blocked on `functional-area-mapping` rather than falling back to a repository-wide scan, which would produce findings with no usage context to weigh them against.
- **The developer reported no performance concerns and none are observable.** Write the file recording both, since a documented clean assessment at a known date is a useful baseline and consistent with the no-findings-still-writes-a-file convention.
- **A finding in code that is demonstrably unreachable or dead.** Record it as unreachable rather than as a live risk, and cross-reference the functional area mapping if it suggests the code is orphaned.
- **A functional area listed in `outstanding.md`.** Its performance characteristics cannot be responsibly assessed without knowing what it does. Record it as not assessable pending resolution.
- **An N+1 pattern against a table the developer confirmed will stay small.** Record it, but note the developer's volume answer alongside it, so the risk is not overstated. The volume context is exactly what makes the finding actionable or not.
- **Performance-relevant behaviour that lives in infrastructure rather than code**, such as connection pool sizing, container resource limits, or a database configuration. Record what is visible from the repository, and note that runtime configuration was not inspected.
- **A reported outage with a known and already-fixed cause.** Record it as historical context with the resolution noted, rather than as a current risk.
- **The application is a background worker with no request path.** The request-path framing does not apply. Reframe the analysis around job duration, batch size, scheduling contention, and queue depth, and record the reframing.

## Frequency

Moderate. Re-run after significant changes to a high-triage functional area, after a performance incident, or when developer-provided volume expectations change.
