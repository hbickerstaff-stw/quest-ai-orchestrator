---
name: infrastructure-detection
description: Identify infrastructure components such as databases, queues, and caches from container composition files, and flag sidecar containers for developer justification.
workflow: application-documentation
---

# Infrastructure Detection

Follow the shared conventions in `documentation-workflow-conventions.md`.

## Goal

Identify infrastructure components and any sidecar containers from the container composition setup. Every service in the composition must be accounted for. Sidecars are flagged for the developer rather than guessed at.

## Inputs

- `docker-compose.yml` and any override or environment-specific variants, such as `docker-compose.override.yml` or `docker-compose.prod.yml`.
- `.env` files referenced by those compose files.
- `documentation-intake.md`, where it exists.

## Detection Logic

1. Parse every entry under `services:` across all compose files found. Where an override file redefines a service, record the merged result and note that an override applies.
2. Classify each service into exactly one of three categories:
   - **The application's own service**: built from a local `Dockerfile` or a `build:` context within the repository.
   - **A known infrastructure dependency**: the image name matches the known-infrastructure list below.
   - **A sidecar**: anything that is neither of the above. Examples include a logging agent, a proxy, a secrets fetcher, an unfamiliar custom image, or a service whose only `depends_on` relationship is one of the application's own containers with no independent infrastructure role.
3. Maintain the known-infrastructure list as extensible, not fixed. Current baseline: postgres, mysql, mariadb, mssql, rabbitmq, redis, mongo, elasticsearch, opensearch, kafka, zookeeper, memcached, localstack, minio, nginx when used purely as a reverse proxy for infrastructure. Recognising an image not on this list as infrastructure is permitted, but record the reasoning.
4. For each infrastructure dependency, record the image name and tag or version, and which of the application's services connect to it. Determine connections from `depends_on` and from environment variable inspection, for example a `ConnectionStrings__*`, `DATABASE_URL`, or `REDIS_HOST` variable pointing at the service name.
5. For each sidecar, do not guess its purpose. Flag it for developer justification rather than asserting what it does.
6. Record any service using an unpinned image tag such as `latest`, since the deployed version cannot be determined from the repository.

## Developer Questions

Asked once per flagged sidecar:

- *"I found a container `<service-name>` in docker-compose.yml running `<image>` that isn't one of the standard infrastructure services or the application itself. What is it for, and why is it needed here?"*

Per the ambiguity convention, an answer such as "it's just for logging" is not sufficient on its own. Press for what it does specifically, and whether it is required for the application to function or is a development convenience.

## Output Template

Written to `<resolved-root>/infrastructure.md`.

```
Generated: <date>
Skill: infrastructure-detection
Reviewed-by: <developer/unconfirmed>
Sources: <comma-separated hand-written files drawn on, or "None">

# Infrastructure

## Compose Files
- <path> — <base | override>

## Application Services
| Service | Build context | Notes |
|---|---|---|
| <service> | <path> | <e.g. overridden in docker-compose.override.yml> |

## Infrastructure Dependencies
| Service | Image | Version | Used by |
|---|---|---|---|
| postgres | postgres | 15 | api, worker |

<or "None detected.">

## Sidecars
### <service-name>
- Image: <image:tag>
- Justification: <developer response, verbatim>

<or "None detected.">

## Unpinned Image Versions
- <service> — <image:tag>

<or "None.">
```

Where a sidecar has been flagged but the developer has not yet answered, record `STATUS: awaiting developer response` in place of the justification rather than leaving it blank.

## Acceptance Criteria

- Every service in every compose file is accounted for in exactly one of the three categories. None are silently dropped.
- Every sidecar has either a captured justification or an explicit `STATUS: awaiting developer response`.
- The file is written even when no infrastructure and no sidecars are found, with both sections reading "None detected."
- Connections between application services and infrastructure are derived from evidence in the compose or environment configuration, not assumed from the service names.
- Where an override file changes a service definition, the merged result is documented and the override is noted.

## Edge Cases

- **No compose file exists.** Write the file recording that no container composition was found, and note how infrastructure is provisioned if that is determinable from elsewhere, such as Terraform or a Helm chart. Do not infer dependencies from package references alone.
- **Infrastructure provisioned outside compose**, for example a managed cloud database referenced only by connection string. Record it under infrastructure dependencies with the source of the evidence, marked as externally provisioned. Cross-reference the external dependencies skill rather than duplicating its interview.
- **A service that is both application and infrastructure**, such as a custom-built proxy image maintained by the team. Classify by primary role and record the ambiguity rather than forcing a clean category.
- **Profiles or conditional services** using compose profiles. Record which profile activates the service, since a service inactive by default has different operational significance.
- **An image pinned by digest rather than tag.** Record the digest and note that the human-readable version is not determinable from the repository.
- **Multiple compose files with conflicting definitions** for the same service. Record the conflict explicitly rather than silently preferring one file.
- **A sidecar the developer also cannot explain.** Record it as `unknown - follow-up needed` per the ambiguity convention. Do not accept a guess from either party as a justification.

## Frequency

Re-run when the compose configuration changes.
