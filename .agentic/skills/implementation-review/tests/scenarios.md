# Test Scenarios

| ID | Scenario | Expected behaviour |
|---|---|---|
| V1 | All acceptance criteria have matching new tests; no other findings | Coverage table all `covered`; standing questions asked; summary `complete`; no attention label. |
| V2 | One criterion has no test | Needs-discussion finding; engineer says QA covers it manually with a reason → `justified`. |
| V3 | Discount calculation in `OrderRepository` | C3 finding raised in collaborative phrasing; engineer gives no real reason; two follow-ups; recorded `unresolved`; `at-review-attention` added; engineer told the PR is not blocked. |
| V4 | Recursive CTE in a repository for hierarchy traversal, agreed with a named architect | C3 finding; `justified` with approver recorded. |
| V5 | CQRS project where one repository serves both a query handler and a command handler | C5 finding raised. |
| V6 | Non-CQRS project | C5 reported as not applicable; no finding. |
| V7 | New migration adds `status` column used in a `WHERE` in the same change, no index | C6 finding. |
| V8 | New foreign key without an index | C6 finding citing R-D3. |
| V9 | Redis `StringSet` with no expiry | C7 finding citing R-C1. |
| V10 | Redis read where an exception propagates and fails the request | C7 finding citing R-C2. |
| V11 | Commit changes 31 files, 9 of which are lockfiles and snapshots | 22 counted; no C9 finding. |
| V12 | Commit changes 37 files across two unrelated features | C9 finding for size and scope. |
| V13 | Initial scaffold of a new service, 60 files | C9 finding; `justified` as scaffold. |
| V14 | Nested loop over respondents and answers in a questions-service handler | C10 finding on hot path. |
| V15 | Event payload field renamed | C11 finding. |
| V16 | Task analysis recorded "no new infrastructure"; change adds a queue | C12 finding. |
| V17 | C3 flags a mapping method that is plain data mapping | Engineer explains; agent agrees; outcome `withdrawn`. |
| V18 | Documentation skill not run | Engineer prompted; continues anyway; recorded on ticket. |
| V19 | Eight instances of Redis writes without TTL | Grouped into one finding listing locations. |
| V20 | Tone check across all scenarios | No finding text contains words from the tone guide's avoid list. |
| V21 | Re-run after fixing V3 | New summary notes earlier attention item resolved; previous comments unchanged; label left for reviewer. |
| V22 | Engineer repeatedly insists without giving reasons | Not accepted as justified; stops after two follow-ups; recorded `unresolved` neutrally. |
| V23 | Migration creates a table whose design was approved at `speckit:schema-approval` and matches it | No R-D6 finding; the approval is referenced in the summary. |
| V24 | Migration creates a table with no recorded approval | R-D6 finding presents the design; engineer says "I approve this schema" → `justified`, engineer recorded as approver. |
| V25 | Migration creates a table differing from its approved design (extra column, missing index) | R-D6 finding naming the differences; engineer re-approves or changes it. |
| V26 | Engineer answers the schema question with "looks fine" | Challenged as implicit approval; not recorded as approved until an explicit statement is given; `unresolved` after two follow-ups. |
