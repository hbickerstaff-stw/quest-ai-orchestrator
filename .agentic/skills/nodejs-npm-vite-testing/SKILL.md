---
name: nodejs-npm-vite-testing
description: Build, modify, review, debug, and test Node.js and Vite projects using npm, including package scripts, dependency management, module systems, dev servers, builds, Vitest or Node test runner unit tests, and CI workflows.
---

# Node.js npm Vite Testing

## Purpose

Deliver maintainable Node.js and Vite projects with predictable dependencies, builds, and tests.

## Use When

- Creating or changing Node.js services, scripts, CLIs, libraries, or Vite applications.
- Managing `package.json`, npm scripts, lockfiles, workspaces, dependency updates, or npm audit results.
- Debugging ESM/CommonJS, bundling, environment variables, dev server, build, or test failures.
- Writing or reviewing unit tests with Vitest or Node's test runner.

## Inputs

- Node.js, npm, Vite, TypeScript, and test framework versions
- `package.json`, lockfiles, workspace config, Vite config, and test config
- Source code, build logs, runtime errors, and failing tests

## Process

1. Confirm Node.js, npm, module type, package manager, and lockfile conventions.
2. Preserve existing scripts, workspace, and build patterns.
3. Treat dependency changes and lockfile changes as part of the implementation.
4. Check ESM/CommonJS compatibility and browser/server runtime boundaries.
5. Use unit tests for isolated logic and integration/browser tests for environment behavior.
6. Verify with install, typecheck, build, lint, and test commands where relevant.

## Outputs

- Node.js or Vite implementation patch
- npm dependency or script changes
- Unit test additions or updates
- Build and CI notes

## Documentation

- [Node.js documentation](https://nodejs.org/docs/latest/api/)
- [npm documentation](https://docs.npmjs.com/)
- [Vite guide](https://vite.dev/guide/)
- [Vitest guide](https://vitest.dev/guide/)
- [Node.js test runner](https://nodejs.org/docs/latest/api/test.html)
