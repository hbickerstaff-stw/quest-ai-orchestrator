---
name: openapi
description: Design, write, review, validate, and evolve OpenAPI descriptions for HTTP APIs, including paths, operations, schemas, parameters, responses, errors, security schemes, examples, versioning, and compatibility.
---

# OpenAPI

## Purpose

Use OpenAPI as a precise contract for HTTP APIs that humans and tooling can understand.

## Use When

- Creating or reviewing API contracts.
- Documenting request and response schemas, errors, examples, authentication, and versioning.
- Generating clients, servers, validation, docs, or tests from OpenAPI.
- Checking API compatibility and contract drift.

## Inputs

- API requirements, consumers, and compatibility constraints
- Existing OpenAPI files, schemas, handlers, tests, and examples
- Authentication, authorization, pagination, filtering, and error model requirements

## Process

1. Define API behavior from consumer workflows and resource semantics.
2. Keep schemas, required fields, nullable behavior, status codes, and errors explicit.
3. Provide examples for common success and failure cases.
4. Document security schemes and authorization expectations.
5. Preserve backwards compatibility unless breaking change is intentional and documented.
6. Validate the document with OpenAPI tooling and compare it to implementation behavior.

## Outputs

- OpenAPI document or patch
- Compatibility and contract notes
- Validation findings
- Consumer-facing examples

## Documentation

- [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
- [OpenAPI Initiative](https://www.openapis.org/)
- [Swagger documentation](https://swagger.io/docs/)
