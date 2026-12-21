# CLAUDE.md

Guidance for Claude Code in this repository. One rule per bullet: the fact or
the instruction, then why in one clause, with exact names.

## What this is

AdCodicem's personal site (articles, resume) at `www.adcodicem.dev`, with
subdomains in the same zone. The site's stack is not chosen yet; today the
repository holds its standard (CI behind `gate`, lint, CodeQL, Scorecard,
Renovate, pre-commit) and its infrastructure under `infra/`. It is public, its
code under the MIT license (ADR 0002).

## Commands

```bash
az bicep lint --file infra/main.bicep
az bicep build-params --file infra/main.bicepparam --stdout > /dev/null
az bicep format --pattern './infra/**/*.bicep' && az bicep format --pattern './infra/*.bicepparam'
pre-commit run --all-files
```

## Rules

- Pull request titles are Conventional Commits; they become the squash commit
  on `main`. `pr-title.yml` checks them apart from `lint.yml`, so that editing
  a pull request reruns no other check.
- `ci.yml`, `lint.yml` and `codeql.yml` run on every pull request and every
  push to `main`: the repository is public, so Actions minutes are free
  (ADR 0002).
- `ci.yml` runs every job, and `gate` needs them all: a new job goes into
  `gate.needs`, never behind a `paths` filter.
- The rulesets require `gate`, `pr-title`, `workflows`, `pre-commit` and
  `CodeQL`: renaming one of these jobs means updating both rulesets.
- When the site's stack is chosen, its language joins `codeql.yml`'s matrix and
  a `dependency-review` job joins `ci.yml` (ADR 0002).
- `pre-commit install` once per clone (a cloud session's
  `.claude/hooks/session-start.sh` does it): a commit then runs the hooks
  `lint.yml` runs, actionlint and zizmor included.
- A merge deploys nothing: `deploy.yml` runs only on a dispatch from `main`,
  and its job that holds the deploy identity runs in the `production`
  environment, which waits for the maintainer's approval: the identity trusts
  that environment only (ADR 0002).
- `infra/` holds only this site's resources (static web app, DNS zone); the
  resource group, identities, budget and Log Analytics belong to the platform
  repository.
- Every value lives in `infra/main.bicepparam`; Azure Verified Modules first,
  pinned to an exact version.
- A subdomain served by another app is a record of the zone here; it never
  takes one of the static web app's two custom domains (Free plan).
- Workflows pin actions by full SHA and are locked in
  `.github/workflows/actions.lock`: after changing a `uses:`, run
  `gh actions-lock --no-narrow`, since without the flag it rewrites the SHA
  pins into tags.
- A decision that outlives a change is an ADR in `docs/adr/`; a changed
  decision is superseded by a new record, never edited.
- Everything is written in American English.

## Known traps

- `bindCustomDomain` stays false until `www` and the apex were bound once by
  hand (README): the deploy identity can't read the status of a new binding, so
  the deployment that creates one hangs.
- Keep `isDefault: true` on the `www` binding: the Bicep type lacks it, but a
  deployment without it turns the apex redirect off.
