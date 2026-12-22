---
name: security-documentation
description: Document authentication, authorisation, data handling, and security anomalies per functional area, flagging every deviation for developer justification without attempting remediation.
workflow: application-documentation
---

# Security Documentation

Follow the shared conventions in `documentation-workflow-conventions.md`. The flag-and-justify rule applies more strictly here than anywhere else in the workflow.

## Goal

Document how the application handles authentication, authorisation, and sensitive data, and record every security-relevant anomaly with a developer justification.

This skill documents and flags. It does not remediate, and it does not assert that the application is secure. An absence of findings is an absence of findings, never a clean bill of health.

## Inputs

- `application-description.md`, specifically the respondent involvement section, which determines how sensitive the data handling questions are.
- The functional area files, which are the unit of analysis.
- The database `definitions.md` files, for identifying columns holding personal or sensitive data.
- `external-dependencies.md` and `infrastructure.md`, for trust boundaries.
- `dependencies.md`, for vulnerability findings already recorded, which are cross-referenced rather than repeated.

## Detection Logic

1. **Establish the sensitivity baseline first.** Read the respondent involvement answer from `application-description.md`. An application on the respondent path handles personal data by definition, and every finding below is weighed against that. Where respondent involvement was recorded as unknown, this is a blocking gap for this skill specifically, and must be resolved before the data handling analysis can be scoped.
2. **Authentication.** Identify the mechanism in use: cookie, JWT bearer, API key, mutual TLS, an external identity provider, or none. Record where it is configured, and record every entry point that is anonymous or unauthenticated, cross-referenced against the functional area entry point lists. An unauthenticated endpoint may be entirely legitimate, such as a health check or a login endpoint, but each one is enumerated rather than assumed benign.
3. **Authorisation.** Record how access decisions are made: role checks, policy-based authorisation, claims inspection, resource-level ownership checks, or none. Per functional area, record whether authorisation is enforced and where. Specifically look for an authenticated endpoint that performs no authorisation check beyond authentication, since that is a materially different posture from an intentionally public endpoint.
4. **Sensitive data handling.** Using the database definitions, identify columns plausibly holding personal or sensitive data. Record how that data is handled in the traced flows: whether it is logged, returned in responses, stored encrypted or in plain text, and whether it crosses a trust boundary into an external service recorded in `external-dependencies.md`.
5. **Secrets.** Identify how secrets are supplied: environment variables, a secrets manager, configuration files, or hardcoded values. Any credential, key, token, or connection string with embedded credentials found committed in the repository is recorded as a finding with its location. **Never record the secret value itself**, only the location and the kind of secret.
6. **Input handling.** Record observable input-handling characteristics against specific locations: raw SQL constructed by string concatenation rather than parameterisation, absent or minimal validation on externally supplied input, deserialisation of untrusted input, unrestricted file upload handling, and redirect targets taken from user input.
7. **Transport and headers.** Record whether HTTPS is enforced, whether CORS is configured permissively, and whether security headers are configured, to the extent any of this is visible from the repository rather than from runtime infrastructure.
8. **Cross-reference rather than repeat.** Vulnerable dependencies are already recorded by `dependency-inventory`. Link to those findings; do not restate the CVE table here.
9. Record every finding against a specific file and line-level location. A finding without a location is not recordable.

## Developer Questions

Every finding in this skill is flagged and justified individually. None are batched, and none are silently accepted as probably fine.

- Per unauthenticated entry point: *"`<endpoint>` in `<area>` is accessible without authentication. Is that intentional, and what's the reasoning?"*

- Per authenticated endpoint with no authorisation check: *"`<endpoint>` requires authentication but performs no further authorisation check. Is any authenticated user intended to be able to call this, or is there a check happening somewhere I haven't found?"*

- Per sensitive data finding: *"`<table>.<column>` looks like it holds personal data, and it's `<logged at file:line / returned by <endpoint> / stored unencrypted / sent to <external service>>`. Can you confirm that's intended and explain the reasoning?"*

- Per committed secret: *"I found what appears to be a `<kind of secret>` committed at `<file:line>`. Can you confirm whether this is a real credential, and whether it needs rotating?"* Asked directly and promptly rather than left to the end of the interview.

- Per input handling finding: *"`<finding>` at `<file:line>` — is the input here trusted for a specific reason, or is this something that needs attention?"*

- Asked once per application: *"Are there any security requirements or constraints on this application I should record — compliance obligations, data residency, retention rules, or anything agreed with a client?"*

- Asked once per application: *"Has this application ever been penetration tested or security reviewed, and if so is there a report I should reference?"*

Per the ambiguity convention, "that should be fine" is never an acceptable recorded justification. Press for why it is fine. Where the developer cannot say, record it as `unknown - follow-up needed` rather than accepting reassurance as a justification. Recording an unresolved security question honestly is far more valuable than closing it on a guess.

## Output Template

Written to `<resolved-root>/security.md`.

```
Generated: <date>
Skill: security-documentation
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Security

> This document records observed characteristics and developer-provided justifications at the generation date. It is not a security assessment, and the absence of findings does not indicate the application is secure.

## Sensitivity Baseline
- Respondent involvement: <Direct / Indirect / None / unknown - follow-up needed>
- Source: application-description.md

## Security Requirements And Constraints
<confirmed paraphrase of developer response, or "None stated">

## Prior Security Review
<confirmed paraphrase of developer response, or "None identified">

## Authentication
- Mechanism: <mechanism>
- Configured in: <file:line>

### Unauthenticated Entry Points
| Entry point | Functional area | Intentional | Justification |
|---|---|---|---|
| <endpoint> | <area> | Yes/No | <justification, verbatim, or "STATUS: awaiting developer response"> |

<or "None — all entry points require authentication.">

## Authorisation
- Mechanism: <role / policy / claims / resource ownership / none>

| Functional area | Enforced | Where | Notes |
|---|---|---|---|

### Authenticated Endpoints Without An Authorisation Check
| Entry point | Functional area | Justification |
|---|---|---|

<or "None.">

## Sensitive Data Handling
| Data | Location | Handling | Crosses trust boundary | Justification |
|---|---|---|---|---|
| <table.column> | <file:line> | <logged / returned / unencrypted> | <service, or No> | <justification, verbatim, or "STATUS: awaiting developer response"> |

<or "No sensitive data handling concerns observed.">

## Secrets Management
- Mechanism: <env vars / secrets manager / config files / hardcoded>

### Committed Secrets
| Kind | Location | Confirmed real | Rotation status |
|---|---|---|---|

<or "None found.">

## Input Handling
| Finding | Location | Functional area | Justification |
|---|---|---|---|

<or "No input handling concerns observed.">

## Transport And Headers
- HTTPS enforced: <Yes / No / Not determinable from repository>
- CORS: <configuration summary, or "Not configured in repository">
- Security headers: <summary, or "None configured in repository">

## Vulnerable Dependencies
See dependencies.md for Trivy findings. Not repeated here.

## Open Follow-Ups
- <item> — <who would know / what is unresolved>

<or "None.">
```

## Acceptance Criteria

- No secret value appears anywhere in the output. Only the location and the kind of secret are recorded.
- Every finding cites a specific file and line location. A finding without one is not recorded.
- Every finding has an individually captured justification or an explicit `STATUS: awaiting developer response`. None are batched, and none are closed with a reassurance such as "that should be fine".
- The document carries the explicit non-assessment disclaimer, and no wording anywhere implies the application has been assessed as secure.
- The respondent involvement baseline is stated and sourced, and a blocking gap is recorded where it is unknown.
- Every unauthenticated entry point is enumerated individually, including those that are obviously legitimate.
- Vulnerable dependency findings are cross-referenced to `dependencies.md` and not restated.
- Both standing questions are asked even where no findings are observed.

## Edge Cases

- **No functional area mapping exists yet.** Authorisation and data handling cannot be meaningfully scoped per area. Record that the skill is partially blocked, and limit the output to the application-wide sections such as authentication mechanism, secrets, and transport.
- **Respondent involvement recorded as unknown.** This blocks the sensitivity baseline. Complete the structural sections, and record the data handling analysis as blocked pending resolution rather than proceeding on an assumption in either direction.
- **No findings at all.** Write the file with each section recording no concerns observed, the disclaimer intact, and both standing questions asked and answered. This is a clean assessment at a date, not a guarantee.
- **Authentication handled entirely outside the application**, for example by an API gateway or a service mesh. Record that the application relies on an external control, and that the control itself was not inspected. This is a significant caveat, not a passing result.
- **A secret that is a placeholder or a known-dummy value.** Still record it with the developer's confirmation that it is not real, rather than omitting it on the agent's own judgment.
- **A committed secret confirmed as real.** Record the location and rotation status. Do not attempt rotation, and do not remove it from the repository as part of this skill, since that is remediation and out of scope.
- **Raw SQL that is parameterised correctly.** Not a finding. Record it only where string concatenation of externally supplied input is actually present, to avoid diluting the findings with noise.
- **An internal-only application behind a network boundary.** Record the boundary as context alongside the findings, but do not use it to dismiss findings, since network position is not itself an authorisation control.
- **The developer disputes a finding.** Record both the observation and the developer's position verbatim, rather than removing the finding. The disagreement is itself information.

## Frequency

Moderate. Re-run after changes to authentication or authorisation, when new entry points are added, when sensitive data handling changes, and alongside `dependency-inventory` re-runs.
