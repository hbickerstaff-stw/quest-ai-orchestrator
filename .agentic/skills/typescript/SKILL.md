---
name: typescript
description: Design, implement, review, and debug TypeScript code, including types, interfaces, generics, modules, async behavior, compiler configuration, strictness, build output, and maintainability.
---

# TypeScript

## Purpose

Use TypeScript to make JavaScript systems safer, clearer, and easier to evolve.

## Use When

- Writing or reviewing TypeScript application, library, or tooling code.
- Designing types, interfaces, generics, discriminated unions, or public APIs.
- Debugging compiler errors, module resolution, build output, or runtime/type mismatches.
- Improving strictness, maintainability, and testability.

## Inputs

- TypeScript version, `tsconfig`, package type, module target, and runtime environment
- Source files, type errors, generated output, and build tooling
- API contracts, data models, and testing requirements

## Process

1. Confirm runtime environment and TypeScript compiler settings.
2. Prefer precise types at boundaries and inferred types inside simple implementations.
3. Model variants with discriminated unions and avoid unchecked `any`.
4. Keep runtime validation separate from compile-time types when external data is involved.
5. Check module system, bundler, and emitted output compatibility.
6. Verify with type checking and relevant tests.

## Outputs

- TypeScript implementation or review
- Type model and API notes
- Compiler/build guidance
- Verification steps

## Documentation

- [TypeScript documentation](https://www.typescriptlang.org/docs/)
- [TypeScript handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- [Node.js TypeScript documentation](https://nodejs.org/docs/latest/api/typescript.html)
