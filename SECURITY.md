# Security policy

## Supported versions

The `main` branch, as deployed to <https://www.adcodicem.dev>. There are no
releases to support.

## Reporting a vulnerability

Please **do not** open a public issue for a vulnerability.

Use GitHub's private vulnerability reporting instead: open the **Security** tab
of this repository, then **Report a vulnerability**. The report stays private
between you and the maintainer, [@AdCodicem](https://github.com/AdCodicem),
until a fix is published. You get a first answer within 14 days.

## How the repository is secured

- No secret is stored here or in GitHub: Azure is reached through OIDC
  federated credentials, and GitHub holds only identifiers, as variables.
- The deploy identity trusts the `production` environment only, which accepts
  `main` and waits for the maintainer's approval; the plan identity trusts
  `pull_request`, which a pull request from a fork never gets a token for
  ([ADR 0002](docs/adr/0002-the-repository-is-public.md)).
- CodeQL analyzes the workflows on every pull request and every push to `main`;
  actionlint, zizmor and gitleaks run on every commit and in CI.
- A leaked static web app deployment token is revoked with
  `az staticwebapp secrets reset-api-key`.
