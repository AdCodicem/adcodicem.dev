# Security policy

This repository is private and has a single maintainer,
[@AdCodicem](https://github.com/AdCodicem). Report a problem to them directly,
never in an issue.

- No secret is stored here or in GitHub: Azure is reached through OIDC
  federated credentials, and GitHub holds only identifiers, as variables.
- What an identity may do, and why: [ADR 0002](docs/adr/0002-oidc-trusts-main-on-github-free.md).
- A leaked static web app deployment token is revoked with
  `az staticwebapp secrets reset-api-key`.
