# Documentation Workflow Conventions

Shared rules for every skill in the `application-documentation` workflow. Skills link to this document rather than restating these rules, so the conventions have exactly one authoritative home.

## Output Root Resolution

Every skill writes to a single resolved documentation root. The root is resolved once, before the first skill runs, and does not change during a run.

Resolution order:

1. An existing `documentation/` directory at the project root.
2. An existing `docs/` directory at the project root.
3. Neither exists: create and use `documentation/` at the project root.

When case 1 or 2 applies, the `documentation-intake` skill runs first and the developer chooses an integration strategy (see below). When case 3 applies, `documentation-intake` is skipped, the root is `documentation/` by convention, and no developer input is needed.

All output paths in skill files are written relative to the resolved root. A skill that documents its output as `tech-stack.md` writes to `<resolved-root>/tech-stack.md`.

## Integration Strategies

Offered by `documentation-intake` only when an existing documentation directory is reused. The chosen strategy is recorded in the intake output and governs where every later skill writes.

- **Nested subfolder**: generated files go in a dedicated subdirectory of the existing root. Hand-written material is untouched. Lowest risk, clearest separation.
- **Merge in place**: generated files sit alongside hand-written files in the same tree. Best when the existing docs are sparse or already structured the same way.
- **Side by side with cross-links**: generated files go in a sibling directory, and both trees gain links to each other. Suits a large, well-maintained existing docs set that should stay visibly distinct.

## Hand-Written Content Is Never Overwritten

Hand-written documentation is a source, not an obstacle.

- Never overwrite, truncate, or rewrite a file the workflow did not generate.
- Where generated output would overlap existing hand-written content, preserve the hand-written version and cite it from the generated file.
- Where hand-written content contradicts what the agent detected, record both and flag the discrepancy. Do not silently prefer either one.
- Treat the existing-documentation inventory as enrichment input: it can corroborate, contradict, or add detail the code does not carry.

A generated file is identified by its front-matter block (below). A file without that block is treated as hand-written.

## File Front Matter

Every generated file starts with this block, so provenance and staleness are visible at a glance:

```
Generated: <date>
Skill: <skill-id>
Reviewed-by: <developer name, or "unconfirmed">
Sources: <comma-separated hand-written files drawn on, or "None">
```

## Scan, Draft, Review, Write

Every skill follows the same shape: automated scan, draft output, developer review, finalized output written to disk immediately. Output is not held in memory pending later steps; a skill that completes has written its files.

## No Findings Still Writes A File

If a skill's automated step finds nothing, it still writes its output file stating "None detected". An agent reading the documentation root later must never have to infer whether a check ran.

One documented exception exists: the database particularities file is genuinely optional and is omitted when nothing is found. Any other exception must be stated in the skill's own `## Edge Cases`.

## Flag And Justify

A detected deviation from an expected pattern halts that check and requires a developer justification, captured verbatim under a `## Justification` heading in the relevant output file. A deviation is never silently downgraded to a note.

Where a justification has been requested but not yet given, record `STATUS: awaiting developer response` explicitly. Never leave the field blank.

## No Ambiguous Answers

No vague, hedged, or non-committal answer is recorded as final, from any skill, at any stage. If an answer could reasonably be read more than one way, ask a narrower follow-up before recording it.

The bar: a different engineer reading the answer months later can act on it without tracking down the original developer.

"I don't know" is a valid, useful answer and is recorded as `unknown - follow-up needed`. It is not the same as a hedge, and the two are never collapsed together. An honest gap is actionable; a hedge dressed as an answer is not.

## Verbatim Questions

Developer questions are asked as written in each skill. Tools may reformat presentation - chat prompt, form field, issue comment - but must not alter the substance of the question.

## Recording Developer Answers

Developer answers are recorded as confirmed paraphrase by default. Verbatim quotation is reserved for the most critical material.

**Paraphrase is the default.** A raw answer is conversational: it assumes shared context, trails off, and answers the question the developer thought was asked. Transcribed into a document it is frequently harder to act on than a clear restatement. Write the answer as documentation prose — in the workflow's own voice, with the context the developer left implicit made explicit.

**Every paraphrase is confirmed before it is recorded.** Play the paraphrase back and ask whether it captures the intent, for example: "I've recorded this as: <paraphrase>. Is that right, or have I misread it?" An unconfirmed paraphrase is not recorded as final; it is `STATUS: awaiting developer confirmation`. Confirming a paraphrase is a chance for the developer to correct or refine, and that is the point of the step.

**Reserve verbatim for where the exact words matter.** Quote directly only when a restatement would lose something material:

- A justification for a flagged deviation, where the reasoning is the record.
- A developer's position where it disputes or contradicts an agent finding.
- A statement of risk, constraint, or commitment that a later reader may be held to.

Outside those cases, a quotation is usually a paraphrase that was not done.

**Never make an answer stronger than it was.** Neither a paraphrase nor a light clean-up may render an answer more confident, more concise, or more favorable than what was said. Where an answer is genuinely uncertain, the paraphrase says so. Compressing away a hedge is the same failure as recording one — see `## No Ambiguous Answers`.

## Cross-References Are Real Links

Cross-references between generated files are relative links to files that exist. Do not restate another file's content in prose instead of linking to it.

## Index Maintenance

The workflow maintains an index at `<resolved-root>/index.md`. It is established by the project structure skill and appended to by every later skill as new files are produced.
