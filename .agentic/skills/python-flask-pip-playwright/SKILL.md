---
name: python-flask-pip-playwright
description: Build, modify, review, debug, and maintain Python applications using Flask, pip, and Playwright, including virtual environments, dependency management, routing, blueprints, request handling, templates, configuration, testing, browser automation, and end-to-end tests.
---

# Python Flask pip Playwright

## Purpose

Deliver maintainable Python web applications with predictable dependency management and reliable browser-level validation.

## Use When

- Creating or changing Flask routes, blueprints, views, templates, request handling, sessions, configuration, error handlers, CLI commands, or WSGI behavior.
- Managing Python dependencies, virtual environments, `requirements.txt`, constraints, editable installs, package metadata, or pip troubleshooting.
- Writing or debugging Flask tests, pytest fixtures, test clients, CLI runner tests, or application context issues.
- Creating or maintaining Playwright browser automation, end-to-end tests, selectors, assertions, fixtures, traces, screenshots, or CI browser setup.
- Diagnosing Python import errors, dependency conflicts, Flask runtime errors, HTTP behavior, browser test failures, or flaky UI automation.

## Inputs

- Python, Flask, pip, pytest, and Playwright versions
- Project layout, virtual environment approach, dependency files, and package metadata
- Flask app factory, routes, blueprints, templates, config, extensions, logs, and failing requests
- Playwright tests, selectors, traces, screenshots, browser logs, and CI output
- Runtime target, database, cache, auth, external service, and deployment constraints

## Process

1. Confirm Python, Flask, pip, and Playwright versions before changing code or dependency files.
2. Preserve existing project layout, app factory pattern, blueprint organization, configuration style, and test conventions.
3. Use virtual environments and pinned or constrained dependencies when reproducibility matters.
4. Keep request parsing, validation, authentication, authorization, sessions, CSRF, and error handling explicit.
5. Use Flask test clients for server-side behavior and Playwright for browser behavior, JavaScript, navigation, and rendered UI.
6. Prefer stable user-facing selectors or explicit test IDs over brittle CSS or text selectors when maintaining Playwright tests.
7. Capture traces, screenshots, console logs, and network evidence when debugging browser failures.
8. Verify changes with focused Python tests, Flask CLI checks, pip install/resolve checks, and Playwright runs where relevant.

## Outputs

- Python or Flask implementation patch
- pip dependency, packaging, or environment changes
- Flask unit/integration test additions or updates
- Playwright browser automation or end-to-end test changes
- Verification commands, artifacts, and remaining risk

## Documentation

- [Python documentation](https://docs.python.org/3/)
- [Python Packaging User Guide](https://packaging.python.org/)
- [pip documentation](https://pip.pypa.io/en/stable/)
- [pip requirements file format](https://pip.pypa.io/en/stable/reference/requirements-file-format/)
- [Flask documentation](https://flask.palletsprojects.com/en/stable/)
- [Flask testing](https://flask.palletsprojects.com/en/stable/testing/)
- [Flask blueprints](https://flask.palletsprojects.com/en/stable/blueprints/)
- [Playwright Python documentation](https://playwright.dev/python/docs/intro)
- [Playwright test generator](https://playwright.dev/python/docs/codegen)
- [Playwright trace viewer](https://playwright.dev/python/docs/trace-viewer)
