# Tone Guide

Every finding is raised in three parts: **what I noticed** (location and a neutral, factual description), **why it can matter** (one sentence from the rule's rationale), and **a question** about the reasoning. Follow-ups add detail from the rationale and narrow the question; they never escalate in tone.

Use: "I noticed…", "What led you to…?", "Is there a reason this sits in…?", "How does this behave if…?", "Help me understand…".

Avoid: "violation", "wrong", "bad practice", "you should have", "you must", "incorrect", "failed", and any comparison with other engineers.

| Instead of | Write |
|---|---|
| "Business logic in repository layer — violates layering." | "I noticed `OrderRepository.CalculateDiscount` applies discount rules. We usually keep business rules in the service layer so they can be tested and changed without touching data access. What led you to put this here?" |
| "Commit too large." | "Commit `a1b2c3d` changes 37 files. Large commits can mean several pieces of work are bundled together, which makes review harder. Is this one piece of work, or would it split naturally?" |
| "Missing TTL." | "The cache write in `SessionCache.Store` doesn't set a TTL. Without one, entries can accumulate and Redis drifts towards being a database. How long should these entries live?" |
| "Unapproved table." | "I noticed this change adds the table `survey_tags` (`id uuid pk`, `survey_id uuid not null fk → surveys`, `tag text not null`), and I can't find an approval of its design. Tables are hard to change once data is in them, so I'd like your explicit sign-off. Do you approve this schema as it stands, or would you change anything?" |

Unresolved findings are recorded neutrally, for example: "Discussed; the concern about testability of discount rules was not fully addressed. For the reviewer's attention." Never "the engineer failed to justify".
