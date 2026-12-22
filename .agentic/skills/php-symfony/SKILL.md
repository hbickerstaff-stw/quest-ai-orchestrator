---
name: php-symfony
description: Build, modify, review, debug, and maintain PHP applications using Composer and the Symfony framework, including dependencies, autoloading, scripts, controllers, routing, services, dependency injection, Doctrine, Twig, forms, validation, security, console commands, tests, queues, deployment, and performance.
---

# PHP Symfony

## Purpose

Deliver maintainable PHP applications that follow Symfony conventions and use the framework's components intentionally.

## Use When

- Creating or changing Symfony controllers, routes, services, commands, event subscribers, forms, validators, templates, or security configuration.
- Managing Composer dependencies, `composer.json`, `composer.lock`, autoloading, scripts, plugins, repositories, or platform requirements.
- Working with Doctrine entities, repositories, migrations, queries, fixtures, or data validation.
- Debugging Symfony runtime errors, container wiring, routing, cache, environment, authentication, authorization, or deployment issues.
- Adding tests, background jobs, mailers, HTTP clients, webhooks, API endpoints, or production configuration to a Symfony application.

## Inputs

- Symfony and PHP versions
- Existing project structure and installed bundles
- `composer.json`, `composer.lock`, configuration files, environment variables, and service definitions
- Routes, controllers, entities, migrations, templates, commands, logs, profiler output, or failing tests
- Runtime target, database, queue, cache, mailer, and deployment constraints

## Process

1. Confirm the Symfony version, PHP version, Composer version, installed packages, and project conventions before changing code.
2. Use Symfony conventions for controllers, routing, services, configuration, dependency injection, and environment-specific behavior.
3. Prefer constructor injection and typed dependencies over service locator access.
4. Keep domain logic out of controllers when it belongs in services, handlers, repositories, or domain objects.
5. Treat request input, authentication, authorization, validation, CSRF, and serialization boundaries explicitly.
6. Use Doctrine migrations for schema changes and keep entity mapping, validation, and persistence behavior consistent.
7. Preserve lockfile intent: use `composer install` for reproducible installs and targeted `composer update vendor/package` for dependency changes.
8. Check PHP platform requirements, extension requirements, autoload mappings, Symfony Flex recipes, and Composer scripts before changing dependency configuration.
9. Clear or warm cache, inspect debug tooling, and run focused tests or console commands when verifying behavior.

## Outputs

- Symfony implementation or patch
- Composer dependency, autoloading, script, or lockfile changes
- Configuration, routing, service, or migration changes
- Test updates or verification commands
- Notes on cache, environment variables, permissions, deployment, and remaining risk

## Documentation

- [PHP documentation](https://www.php.net/docs.php)
- [Composer documentation](https://getcomposer.org/doc/)
- [Composer basic usage](https://getcomposer.org/doc/01-basic-usage.md)
- [Composer command-line interface](https://getcomposer.org/doc/03-cli.md)
- [Composer schema](https://getcomposer.org/doc/04-schema.md)
- [Symfony documentation](https://symfony.com/doc)
- [Symfony setup](https://symfony.com/doc/current/setup.html)
- [Symfony controllers](https://symfony.com/doc/current/controller.html)
- [Symfony routing](https://symfony.com/doc/current/routing.html)
- [Symfony services and dependency injection](https://symfony.com/doc/current/service_container.html)
- [Symfony Doctrine](https://symfony.com/doc/current/doctrine.html)
- [Symfony security](https://symfony.com/doc/current/security.html)
- [Symfony testing](https://symfony.com/doc/current/testing.html)
- [Symfony deployment](https://symfony.com/doc/current/deployment.html)
