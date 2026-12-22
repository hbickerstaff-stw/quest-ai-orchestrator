---
name: oauth-jwt-auth0
description: Design, review, implement, and troubleshoot OAuth 2.0, JWT, OpenID Connect, and Auth0 authentication and authorization flows, including tokens, scopes, claims, audiences, issuers, PKCE, refresh tokens, sessions, APIs, and security risks.
---

# OAuth JWT Auth0

## Purpose

Use OAuth, JWT, OpenID Connect, and Auth0 safely for authentication, authorization, and API access control.

## Use When

- Designing or reviewing login, authorization, API protection, token validation, or session flows.
- Working with Auth0 tenants, applications, APIs, rules/actions, scopes, claims, or callbacks.
- Debugging invalid tokens, audience/issuer mismatches, refresh token behavior, CORS/callback issues, or authorization failures.
- Checking OAuth/JWT implementation security.

## Inputs

- Identity provider, OAuth flow, application type, API audience, scopes, claims, issuer, and tenant configuration
- JWT headers and claims, JWKS, token validation code, session config, and callback URLs
- Security requirements, user roles, permissions, and threat model

## Process

1. Confirm whether the problem is authentication, authorization, delegation, or session management.
2. Choose the OAuth/OIDC flow appropriate to the client type; prefer authorization code with PKCE for public clients.
3. Validate JWT issuer, audience, signature, expiration, not-before, algorithm, and key rotation behavior.
4. Keep access tokens, ID tokens, and refresh tokens distinct.
5. Avoid storing tokens in unsafe browser storage when safer options exist.
6. Treat scopes, claims, roles, and permissions as server-enforced authorization inputs, not UI hints.
7. Review callback URLs, CORS, logout, refresh token rotation, and tenant configuration.

## Outputs

- OAuth/OIDC/Auth0 design or review
- Token validation and authorization guidance
- Configuration and security findings
- Test and troubleshooting steps

## Documentation

- [OAuth 2.0](https://oauth.net/2/)
- [JSON Web Token RFC 7519](https://www.rfc-editor.org/rfc/rfc7519)
- [Auth0 documentation](https://auth0.com/docs)
- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
