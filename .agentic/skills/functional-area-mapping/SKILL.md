---
name: functional-area-mapping
description: Discover an application's functional areas conversationally and trace each as a vertical slice from entry point to database, carrying unresolved items forward between runs.
workflow: application-documentation
---

# Functional Area Mapping

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Identify functional areas and trace each as a vertical slice from entry point to database.

This skill is explicitly expected to be re-run multiple times over an application's life, not treated as a one-and-done pass. It carries unresolved items forward between runs.

## Inputs

- Full repository.
- `application-description.md`, as purpose context.
- `architecture.md` and the per-project READMEs, for project purposes.
- The database `definitions.md` files, for table tracing.
- `functional-areas/outstanding.md` from any prior run of this skill, where present.

## Detection Logic

### Re-run behaviour

Checked before Pass 1, on every run after the first.

Where `outstanding.md` exists and is non-empty, **start there**. Ask the developer whether they would like to work through the outstanding items before anything else, and if so, go through them one at a time in the same conversational style as Pass 1. Only once outstanding items have been addressed, or explicitly deferred again, does the skill move on to checking for new or changed functional areas.

- *"Last time we documented this application, there were `<N>` service(s)/feature(s) we didn't fully resolve: `<list>`. Want to work through any of these now before I look for anything new?"*

### Pass 1 — discovery

1. Read `application-description.md` for the application's stated purpose. Use it to sanity-check the functional area groupings below. A proposed area that does not fit the stated purpose is a signal to look again, not necessarily to discard it.
2. **Entry point search, controllers first.** Find controller classes as the primary and most reliable signal of what the application does from the outside.
   - .NET: search for classes and files matching the `*Controller` naming convention. This is a strong, consistent convention and gives a fast, high-confidence starting list.
   - PHP: search for route definitions and their target handler classes and methods, since PHP does not share the same suffix convention as reliably.
   - This search is a **starting point, not exhaustive**. It reliably surfaces most functionality but may miss entry points that do not follow the convention, such as message queue consumers, scheduled jobs, and background workers with no HTTP controller. Check for these separately using the project structure from `architecture.md`, and fold them into the candidate list rather than leaving them undiscovered because they did not match the controller pattern.
3. **Navigate down through the service layer from each entry point.** For each controller found, trace its constructor-injected and called dependencies down into the service layer, to build a picture of what each controller actually does and which services cluster together. This descent is what turns a bare list of endpoints into a genuine understanding of functional groupings rather than an API surface listing.
4. Group endpoints into candidate functional areas by naming convention, controller grouping, and shared service dependencies. Endpoints calling the same core services are likely the same functional area.
5. Produce a first-pass list of functional area names with a one-line description each.
6. **Completeness check.** Cross-check the candidate list against the full controller inventory from step 2. Every controller must appear under at least one functional area, and a controller may legitimately belong to more than one. Any controller not assigned to an area is a gap that must be resolved before this pass is complete, by folding it into an existing area, creating a new one, or discussing it with the developer. This is a floor, not a ceiling: individual areas may have sub-functions, features, or modules beneath them, and controller-to-area mapping is the minimum starting granularity rather than the final structure.
7. Where the application has a large number of services, apply the same assignment process to them. Do not stop at controller-level assignment when the service layer is large enough that meaningful sub-structure exists beneath a single area.

### Pass 2 — per confirmed functional area

1. From the area's entry points, trace the call graph: entry point, service or services, repository or data-access layer, and the tables touched. Cross-reference the database definitions.
2. Record every file touched along this trace as the key files for that area.
3. Where the developer has only partial knowledge, record whatever mapping can be independently traced from the code, note explicitly which parts come from the developer's business-level description versus the agent's own code trace, and flag the gap between the two rather than presenting a seamless result that overstates confidence.

## Developer Questions

- *"Here's my first pass at this application's key functional areas, based on the controllers and the services beneath them: `<list>`. Does this look right? Anything missing — especially any functionality that isn't driven by a controller, like background jobs or message consumers — or that's wrongly grouped or should be split apart?"*

- Completeness follow-up, only where step 6 finds unassigned controllers: *"I found `<N>` controller(s) I couldn't confidently place in any of these functional areas: `<list>`. Can you help me understand what each one does and where it fits?"* Ask per controller or in a small batch, not all at once where the list is long, so the conversation stays manageable.

This entire process is run **conversationally, not as a one-shot list-and-confirm**. Walk the developer through the mapping area by area, and service by service where the service layer warrants it, rather than presenting the whole thing at once and asking for a single yes or no. Talking it through surfaces a better and more accurate description of the application than a static list ever will. Treat it as genuine discovery, not validation.

### Handling incomplete developer knowledge

Applies throughout both passes. It is expected, especially on a larger application, that the developer may not have complete current knowledge of every feature. Two distinct situations arise and are recorded differently, never collapsed into a generic "unsure":

- **Full uncertainty**: the developer does not know what a service or feature does at all. Record it in `outstanding.md` as needing follow-up. Do not guess at a description to fill the gap.
- **Partial knowledge**: the developer knows a feature exists and can describe it at a business level but cannot confidently map it to the code that implements it, or can point at the code but is unsure of its full functional purpose. This is **not a failure case**. Even a partial description is genuinely useful and must be captured as-is in the relevant functional area file, clearly marked as partial, rather than omitted or force-completed with a guess.

In both cases, acknowledge this directly and normalise it, for example *"No problem if you're not sure on this one — we can mark it as needing follow-up rather than guessing"* or *"That's still useful even without the code mapping — I'll note what you've told me and flag the code-level detail as outstanding"*, rather than pushing for false certainty or silently dropping a partial answer.

## Output Template

### Per functional area

Written to `<resolved-root>/functional-areas/<area-name>.md`.

```
Generated: <date>
Skill: functional-area-mapping
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# <Area Name>

## Description
<one paragraph, from discovery pass — marked "(partial — see Outstanding)" if the developer's description was incomplete>

## Entry Points
- <HTTP verb + route, or equivalent>

## Flow
<entry point> → <service(s)> → <repository/data layer> → <table(s)>
<or, where only partially traceable: "Partial — see Outstanding for what's unresolved">

## Key Files
- <path> — <role in this flow>

## Tables Touched
- <table> (from <connection-name>)

## Sub-Functions / Modules (if any)
- <sub-function name> — <brief note, marked "(partial)" where applicable>
```

### Coverage map

Written to `<resolved-root>/functional-areas/coverage-map.md`.

```
Generated: <date>
Skill: functional-area-mapping
Reviewed-by: <developer/unconfirmed>
Sources: None

# Functional Area Coverage Map

## Controllers
| Controller | Functional Area(s) | Status |
|---|---|---|
| <Controller> | <area(s)> | Confirmed |
| <Controller> | — | Needs follow-up — developer unsure |

## Non-Controller Entry Points
| Entry point | Type | Functional Area(s) | Status |
|---|---|---|---|
| <name> | Queue consumer / Scheduled job / Worker | <area(s)> | Confirmed |

## Services (where applicable — larger applications only)
| Service | Functional Area(s) | Status |
|---|---|---|
```

### Outstanding items

Written to `<resolved-root>/functional-areas/outstanding.md`. Read at the start of every subsequent run.

```
Generated: <date>
Skill: functional-area-mapping
Reviewed-by: <developer/unconfirmed>
Sources: None

# Outstanding Items

## Full Uncertainty (developer doesn't know what this does)
- <service/controller/feature> — first flagged: <date>

## Partial Knowledge (developer described it, but code mapping is incomplete — or vice versa)
- <feature> — what's known: <summary> — what's missing: <code mapping / functional purpose / etc.> — first flagged: <date>
```

Items are removed from this file once resolved in a later run, not marked resolved in place. This file always reflects the current live set of gaps.

## Acceptance Criteria

- Every functional area file traces an unbroken path from entry point to at least one table, or explicitly notes where the trace terminates without a database or is only partially traceable.
- Functional area groupings are checked against `application-description.md` rather than derived from the code in isolation.
- Every controller appears in `coverage-map.md` with either a confirmed area assignment or an explicit needs-follow-up status. None are silently dropped.
- Non-controller entry points are actively searched for and recorded, not omitted because they did not match the controller convention.
- `outstanding.md` is always current: populated with genuinely unresolved items and pruned of anything resolved in the current run.
- Any run after the first begins by offering to work through `outstanding.md` before anything else.
- Partial developer knowledge is captured and clearly marked as partial, never discarded and never silently completed with an agent guess presented as fact.
- The interview is conducted conversationally, area by area, not as a single batch confirmation.

## Edge Cases

- **An application with no controllers at all**, such as a pure worker or consumer service. The controller search returns nothing, which is not a failure. Shift the entry point search entirely to queue consumers, scheduled jobs, and hosted services, and record the entry point type used.
- **A controller belonging to several functional areas.** Record it under each, since forcing a single assignment loses information. The coverage map supports multiple areas per controller deliberately.
- **An area whose trace terminates without touching a database**, for example a proxy endpoint or a health check. Record the termination point explicitly rather than treating the absent table as an incomplete trace.
- **A developer who defers all outstanding items again.** This is acceptable. Leave them in `outstanding.md` with their original first-flagged date preserved, so the age of a gap remains visible across runs.
- **An outstanding item that is resolved by code changes rather than by the developer**, for example a service deleted since the last run. Remove it and note the resolution reason.
- **A very large application** where walking every service conversationally is impractical in one session. Cover areas in priority order, record which areas were covered in this run, and leave the rest in `outstanding.md` rather than producing a shallow pass over everything.
- **Generated or scaffolded controllers** with no real functionality. Record them as such rather than inventing a functional area for them.
- **The developer disagrees with the agent's grouping entirely.** The developer's grouping wins. Record the agent's original grouping only where the discrepancy is informative, for example where the code structure genuinely does not match the intended functional structure.

## Frequency

Moderate to high. Expected to be re-run multiple times over an application's life as functional areas change and outstanding items are resolved. Can be invoked standalone without repeating the structural skills, though it still depends on `application-description.md` existing.
