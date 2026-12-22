---
name: swagger
description: Use Swagger ecosystem tooling for OpenAPI documentation, editors, UI rendering, client/server generation, validation, and API contract workflows.
---

# Swagger

## Purpose

Use Swagger tooling to create, render, validate, and operationalize OpenAPI contracts.

## Use When

- Working with Swagger UI, Swagger Editor, Swagger Codegen, or SwaggerHub-style workflows.
- Rendering API documentation from OpenAPI.
- Validating or generating clients and servers from API contracts.
- Debugging contract/documentation mismatch in Swagger tooling.

## Inputs

- OpenAPI document and target Swagger tool
- API documentation, generation, or validation requirements
- Build, CI, or publishing workflow constraints

## Process

1. Confirm the OpenAPI version and Swagger tool compatibility.
2. Validate the OpenAPI document before generating or publishing.
3. Check generated code or rendered docs for missing examples, auth schemes, and error models.
4. Treat generated code as an artifact that must be reviewed and tested.
5. Keep generated docs and source contracts synchronized.

## Outputs

- Swagger tooling guidance or configuration
- Validation and rendering notes
- Generation workflow recommendations
- Contract drift findings

## Documentation

- [Swagger documentation](https://swagger.io/docs/)
- [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
- [Swagger UI](https://swagger.io/tools/swagger-ui/)
