---
name: frontend-build-dependencies-testing
description: Manage frontend build, dependency, and testing systems, including npm, pnpm, Yarn, Vite, Vitest, Playwright, lockfiles, package scripts, environment variables, bundling, dev servers, CI, and browser test artifacts.
---

# Frontend Build Dependencies Testing

## Purpose

Keep frontend projects reproducible, buildable, testable, and maintainable across local development and CI.

## Use When

- Managing `package.json`, lockfiles, package scripts, workspaces, dependencies, or package manager behavior.
- Configuring or debugging Vite dev servers, builds, plugins, environment variables, aliases, and asset handling.
- Writing or reviewing unit, component, integration, or end-to-end tests.
- Debugging Vitest, Playwright, browser automation, CI, coverage, snapshots, traces, or flaky tests.
- Migrating package managers, build tools, or test frameworks.

## Inputs

- Node.js version, package manager, lockfile, workspace layout, and `package.json`
- Vite, Vitest, Playwright, TypeScript, ESLint, and framework versions
- Build/test config files, CI workflows, environment variables, logs, traces, screenshots, and failure output
- Browser targets and runtime constraints

## Process

1. Confirm Node.js version, package manager, lockfile ownership, workspace conventions, and install command.
2. Treat lockfile changes as intentional dependency changes that require review.
3. Preserve existing scripts and config patterns unless the change explicitly migrates tooling.
4. Check dev/build/test environments separately; a dev server passing does not prove production build correctness.
5. Keep environment variables explicit and avoid leaking secrets into client bundles.
6. Use unit tests for isolated logic, component tests for rendered behavior, and Playwright for browser workflows.
7. Prefer user-facing selectors and accessibility queries in tests; use test IDs only when semantics are insufficient.
8. Preserve machine-readable test output and browser artifacts when debugging CI failures.

## Outputs

- Package, build, or test configuration guidance
- Dependency and lockfile review notes
- Unit/component/e2e testing recommendations
- CI and browser artifact troubleshooting steps

## Documentation

- [npm documentation](https://docs.npmjs.com/)
- [pnpm documentation](https://pnpm.io/motivation)
- [Yarn documentation](https://yarnpkg.com/getting-started)
- [Vite guide](https://vite.dev/guide/)
- [Vitest guide](https://vitest.dev/guide/)
- [Playwright documentation](https://playwright.dev/docs/intro)
