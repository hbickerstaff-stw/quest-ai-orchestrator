---
name: react
description: Build, modify, review, debug, and test React applications and components, including hooks, state, effects, context, forms, routing integration, rendering behavior, accessibility, TypeScript, Vite builds, dependency management, and React Testing Library or Playwright tests.
---

# React

## Purpose

Deliver maintainable React interfaces with predictable rendering, state, effects, accessibility, build behavior, and tests.

## Use When

- Creating or changing React components, hooks, context, forms, state, effects, or UI behavior.
- Debugging rendering, hydration, Strict Mode, stale closures, dependency arrays, memoization, or component lifecycle issues.
- Reviewing React + TypeScript types, props, state models, and component contracts.
- Managing React dependencies, Vite builds, npm/pnpm/Yarn lockfiles, or React-related test setup.
- Writing or debugging React Testing Library, Vitest, Playwright, or browser-based tests.

## Inputs

- React, React DOM, TypeScript, Node.js, package manager, Vite, and test framework versions
- Component source, hooks, state flow, props, routes, forms, and styling conventions
- `package.json`, lockfiles, Vite/test config, build logs, test failures, screenshots, and browser traces
- Accessibility and browser support requirements

## Process

1. Confirm React version, rendering mode, framework/build tool, package manager, and test setup.
2. Preserve component conventions, state management approach, styling system, and project structure.
3. Keep components pure during render; put side effects in the right effect or event boundary.
4. Treat dependency arrays, stale closures, derived state, memoization, and context re-renders as correctness and performance concerns.
5. Validate external data at runtime; TypeScript types alone do not validate API responses.
6. Use accessible markup and user-facing queries in tests.
7. Review dependency and lockfile changes with the build/test impact.
8. Verify with typecheck, build, unit/component tests, and browser tests when relevant.

## Outputs

- React implementation or review
- Component state and rendering notes
- Dependency/build/test guidance
- Accessibility, browser, and verification notes

## Documentation

- [React documentation](https://react.dev/learn)
- [React API reference](https://react.dev/reference/react)
- [React Testing Library](https://testing-library.com/docs/react-testing-library/intro/)
- [Vite guide](https://vite.dev/guide/)
- [Vitest guide](https://vitest.dev/guide/)
- [Playwright documentation](https://playwright.dev/docs/intro)
