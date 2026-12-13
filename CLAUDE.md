# CLAUDE.md

Guidance for Claude Code in this repository. One rule per bullet: the fact or
the instruction, then why in one clause, with exact names.

## What this is

AdCodicem's personal site (articles, resume) at `www.adcodicem.dev`, with
subdomains in the same zone. The site's stack is not chosen yet; today the
repository holds its standard (CI behind `gate`, lint, Renovate, pre-commit) and
its infrastructure under `infra/`.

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
- `ci.yml` runs every job on every pull request, and `gate` needs them all: a
  new job goes into `gate.needs`, never behind a `paths` filter.
- `ci.yml` and `lint.yml` run on pull requests only, in few jobs on
  `ubuntu-slim`, because Actions minutes are counted on this private repository
  and each job is billed by the started minute (ADR 0003 of `AdCodicem/infra`);
  a job goes on `ubuntu-latest` only when it needs Docker, more than one CPU or
  more than 15 minutes.
- `lint.yml` also runs on a push to `main` that changes `.pre-commit-config.yaml`
  or `lint.yml`, because a cache saved by a pull request serves only that pull
  request: the hooks built there land in `main`'s cache, which every pull
  request restores instead of building them again (a minute and a half).
- `pre-commit install` once per clone (a cloud session's
  `.claude/hooks/session-start.sh` does it): a commit then runs the hooks
  `lint.yml` runs, actionlint and zizmor included.
- A merge deploys nothing: `deploy.yml` runs only on a dispatch from `main`,
  because GitHub Free gives a private repository no environment to gate it
  (ADR 0002 of the platform repository, `AdCodicem/infra`).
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
