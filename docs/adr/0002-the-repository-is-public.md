# 2. The repository is public

Date: 2026-12-21

## Status

Accepted

## Context

The repository was private on a personal GitHub Free account. Its workflows
drew on the account's monthly allowance of Actions compute, so they ran on
pull requests only, in few jobs on `ubuntu-slim`, Renovate updated it once a
week, and nothing could gate a deployment: a private repository on GitHub Free
has no rulesets and no environments, so the deploy identity trusted the `main`
branch (ADR 0002 of the private platform repository).

The account's allowance still ran out in December 2026, and the private
platform repository's ADR 0004 made this repository and `atlas-gourmand`
public, after an audit of their whole history found no secret and no personal
e-mail address. On a public repository, standard GitHub-hosted runners are
free, and GitHub Free adds rulesets, environments with required reviewers,
CodeQL, secret scanning and private vulnerability reporting.

## Decision

- The repository is public; its code is under the MIT license.
- It follows the account's standard for a public repository:
  - `ci.yml` and `lint.yml` run on every pull request and every push to `main`;
    `lint.yml` has the `workflows` and `pre-commit` jobs.
  - `codeql.yml` analyzes the workflows (`actions`; CodeQL has no Bicep) on
    every pull request, every push to `main` and weekly; `scorecards.yml`
    reports the OpenSSF Scorecard.
  - The rulesets `main` and `main-human-gates` require `gate`, `pr-title`,
    `workflows`, `pre-commit` and `CodeQL`; Renovate's App is exempt from the
    second one.
  - Renovate updates the repository at any time.
- `deploy.yml` still runs only on a dispatch from `main`, and its
  `infrastructure` job runs in the `production` environment, which accepts
  `main` only and requires the maintainer's approval. The deploy identity
  trusts that environment's subject; the plan identity keeps `pull_request`,
  which a pull request from a fork never gets a token for.
- No dependency review job: the repository has no package manifest (its only
  dependencies are Azure Verified Modules, which the dependency graph does not
  read, and actions, which are pinned, locked and audited by zizmor).

## Consequences

- Every change is checked again once on `main`, and the workflows are scanned
  for weaknesses; none of it costs Actions minutes.
- A production deployment waits for an approval in the job that holds the
  deploy identity; a workflow on `main` alone no longer obtains it, once the
  platform drops the identity's `main` credential.
- The history, issues, pull requests and workflow logs are public, what-if
  outputs included: they name resources and the subscription ID, which are
  identifiers, not credentials.
- When the site's stack is chosen, its language joins CodeQL's matrix, and a
  dependency review job joins `ci.yml` with its first package manifest.
