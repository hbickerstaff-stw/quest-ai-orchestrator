# Architectural Significance Criteria

The single definition of "significant enough to need an ADR", shared by the `adr` skill and `task-analysis`. Both load this file rather than carrying their own copy, so the two can never drift into disagreeing about whether a ticket needs an ADR.

An ADR is required when a decision matches **at least one category** below **and** fails the reversal test. Both conditions. A category match alone is not enough.

The test is deliberately reluctant. The expected rate is **one or two ADRs per application per quarter**; if ADRs are being produced much more often than that, the threshold is being applied too loosely. When in doubt, the answer is no ADR — the design reasoning is still captured in `task-analysis.md`, which is where routine choices belong.

## Categories

| ID | Category | Examples | Typical source in task analysis |
|---|---|---|---|
| SG1 | New infrastructure or external dependency | A new datastore, queue, cache cluster, cloud service, pipeline, or third-party service. | D1.4 |
| SG2 | New or changed integration between services | A new service-to-service call path, a new event, or a non-backward-compatible change to an API contract or event schema. | D4.3, D5.1–D5.3 |
| SG3 | Change to service boundaries | A new service, or splitting, merging or retiring a service; moving a responsibility from one service to another. | D4.1, D4.2 |
| SG4 | Change to data ownership or data model structure | A new system of record, moving ownership of data between services, or a restructure of core tables needing a data migration. | D3.3 |
| SG5 | Change to a core pattern or framework in the application | Adopting or dropping CQRS, changing ORM, introducing a new messaging or concurrency pattern across the application, changing authentication approach. | D4.2 |
| SG6 | Structural change on the respondent completion path | Changing how the hot-path services communicate, store or process data — not a local code change within them. | D3.1 |
| SG7 | Lasting departure from an architecture rule | An exception that will shape future work, such as Redis as a system of record for a capability, rather than a one-off local exception. | Review rule exceptions |

## Reversal test

> Could this decision be reversed within a single sprint, by one team, without a data migration and without a coordinated deployment across services?

| Answer | Result |
|---|---|
| Yes | **No ADR**, even where a category matched. The reasoning stays in `task-analysis.md`. |
| No | **ADR required.** |
| Not sure | **Borderline.** Default to no ADR, tell the engineer, and offer to proceed if they or an architect think it is warranted. |

## Not significant

Examples that match no category, or pass the reversal test, and are recorded here so the test is not applied more broadly than intended:

- A new endpoint that follows the application's existing patterns.
- Adding an index, a column, or a backward-compatible field to an event.
- A refactor within a service that does not change its interfaces.
- A library upgrade that does not change the application's architecture.
- Configuration, feature flags, TTL changes.
- A local rule exception already handled at code review.

## Worked example

A proposal to route translation updates via a GitHub Action, to a build artifact, into a GCP bucket matches **SG1** (new pipeline and storage) and **SG2** (new integration path for the participation front end). It fails the reversal test once other applications depend on the bucket, so it requires an ADR.

The instructive part is what the ADR then forces: the options section must set out the existing-endpoint alternative seriously, with a real advantage and a specific reason for rejection. Writing that option out properly is likely to be what changes the decision. That is the value of the record, and the reason the options rules are the strictest part of the `adr` skill.

## Applying the test

State to the engineer which category matched and on what evidence, then the reversal test result. A test whose reasoning is invisible cannot be argued with, and being argued with is how a wrong match gets corrected.

Where the skill finds an ADR required and the engineer disagrees, the engineer names the senior architect who agreed none is needed. That is recorded as reported and the matter ends there — the skill does not argue past a named architect.
