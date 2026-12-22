---
name: vue
description: Build, modify, review, debug, and test Vue applications and components, including Composition API, Options API, reactivity, props, emits, slots, directives, routing integration, Pinia integration, TypeScript, Vite builds, dependency management, Vue Test Utils, Vitest, and Playwright tests.
---

# Vue

## Purpose

Deliver maintainable Vue interfaces with predictable reactivity, component contracts, build behavior, and tests.

## Use When

- Creating or changing Vue components, composables, props, emits, slots, directives, templates, or reactive state.
- Debugging reactivity, watchers, computed values, lifecycle hooks, template rendering, hydration, or component communication.
- Reviewing Vue + TypeScript types, component APIs, state models, and integration boundaries.
- Managing Vue dependencies, Vite builds, npm/pnpm/Yarn lockfiles, or Vue-related test setup.
- Writing or debugging Vue Test Utils, Vitest, Playwright, or browser-based tests.

## Inputs

- Vue, TypeScript, Node.js, package manager, Vite, and test framework versions
- Component source, composables, props/emits definitions, stores, routes, templates, and styling conventions
- `package.json`, lockfiles, Vite/test config, build logs, test failures, screenshots, and browser traces
- Accessibility and browser support requirements

## Process

1. Confirm Vue version, API style, build tool, package manager, and test setup.
2. Preserve component conventions, composable patterns, state management approach, and project structure.
3. Keep props, emits, slots, and component contracts explicit.
4. Treat refs, reactive objects, computed values, watchers, and lifecycle hooks as correctness boundaries.
5. Avoid mutating props directly; define clear ownership for state changes.
6. Validate external data at runtime; TypeScript types alone do not validate API responses.
7. Use Vue Test Utils or Testing Library-style user behavior tests for component behavior, and Playwright for browser workflows.
8. Verify with typecheck, build, unit/component tests, and browser tests when relevant.

## Outputs

- Vue implementation or review
- Reactivity and component contract notes
- Dependency/build/test guidance
- Accessibility, browser, and verification notes

## Documentation

- [Vue guide](https://vuejs.org/guide/introduction.html)
- [Vue API reference](https://vuejs.org/api/)
- [Vue Test Utils](https://test-utils.vuejs.org/)
- [Vite guide](https://vite.dev/guide/)
- [Vitest guide](https://vitest.dev/guide/)
- [Playwright documentation](https://playwright.dev/docs/intro)
