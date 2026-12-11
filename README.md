# adcodicem.dev

AdCodicem's personal site: articles and resume, at <https://www.adcodicem.dev>,
with subdomains in the same DNS zone. The site's stack is not chosen yet: this
repository holds the repository standard and the infrastructure only. The
diagrams are in [docs/architecture.md](docs/architecture.md).

## Layout

| Path | Content |
| --- | --- |
| `infra/` | Bicep: the static web app (Free plan) and the `adcodicem.dev` DNS zone, in `rg-adcodicem` |
| `.github/workflows/ci.yml` | Bicep lint, build, format, and what-if on pull requests, behind `gate` |
| `.github/workflows/deploy.yml` | the `adcodicem` deployment stack, on a dispatch from `main` |

The resource group, the deploy and plan identities, the budget and the shared
Log Analytics workspace come from the private platform repository
`AdCodicem/infra`.

## Deploying

A merge deploys nothing: run **deploy** from the Actions tab, on `main`. It
needs these repository variables (identifiers, not secrets), from the
platform's outputs: `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`,
`AZURE_CLIENT_ID`, `AZURE_PLAN_CLIENT_ID`, `AZURE_RESOURCE_GROUP`
(`rg-adcodicem`).

## Moving the domain from OVH (once)

1. Deploy: the zone already holds the OVH mail records (MX, SPF).
2. At OVH, replace the domain's DNS servers with the zone's four name servers
   (`az network dns zone show -g rg-adcodicem -n adcodicem.dev --query nameServers`).
   The domain stays registered at OVH.
3. Set `bindCustomDomain = true` in `infra/main.bicepparam` and deploy:
   `www.adcodicem.dev` is validated through its CNAME.
4. In the portal, static web app › Custom domains › Add › **Custom domain on
   Azure DNS**, pick `adcodicem.dev` for the apex, then make `www` the default
   domain.

## Working on it

```bash
pre-commit install
az bicep lint --file infra/main.bicep
az bicep build-params --file infra/main.bicepparam --stdout > /dev/null
```

Pull request titles are Conventional Commits; they become the squash commit on
`main`. All rights reserved: this repository is private and has no license.
