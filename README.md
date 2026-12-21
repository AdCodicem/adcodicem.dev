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
| `.github/workflows/codeql.yml` | CodeQL over the workflows |
| `.github/workflows/deploy.yml` | the `adcodicem` deployment stack, on a dispatch from `main`, approved in the `production` environment |

The resource group, the deploy and plan identities, the budget and the shared
Log Analytics workspace come from the private platform repository
`AdCodicem/infra`.

## Deploying

A merge deploys nothing: run **deploy** from the Actions tab, on `main`, then
approve its `infrastructure` job, which waits in the `production` environment.
It needs these repository variables (identifiers, not secrets), from the
platform's outputs: `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`,
`AZURE_CLIENT_ID`, `AZURE_PLAN_CLIENT_ID`, `AZURE_RESOURCE_GROUP`
(`rg-adcodicem`).

## Moving the domain from OVH (once)

1. Deploy: the zone already holds the OVH mail records (MX, SPF).
2. At OVH, replace the domain's DNS servers with the zone's four name servers
   (`az network dns zone show -g rg-adcodicem -n adcodicem.dev --query nameServers`).
   The domain stays registered at OVH.
3. Bind both names by hand, once, signed in with `az login` as an owner. The first
   binding can't come from **deploy**: Azure serves its status at subscription
   scope, where the deploy identity reads nothing, and the deployment hangs.

   ```bash
   az staticwebapp hostname set -g rg-adcodicem -n stapp-adcodicem --hostname www.adcodicem.dev
   az staticwebapp hostname set -g rg-adcodicem -n stapp-adcodicem --hostname adcodicem.dev \
     --validation-method dns-txt-token --no-wait
   az staticwebapp hostname show -g rg-adcodicem -n stapp-adcodicem --hostname adcodicem.dev \
     --query validationToken -o tsv
   az network dns record-set txt add-record -g rg-adcodicem -z adcodicem.dev -n '@' -v <token>
   ```

   The apex is ready once `hostname show` reports `Ready`, an hour or more later.
4. Set `bindCustomDomain = true` in `infra/main.bicepparam` and deploy: both bindings
   are then part of the stack, `www.adcodicem.dev` becomes the default domain, to
   which the apex redirects, and the validation token, no longer needed, goes away.
5. DNSSEC: the deployment signs the zone. Read its DS record and enter it at OVH
   (domain › DS records; OVH's own DNSSEC stays off, its servers no longer answer):

   ```bash
   az network dns zone show -g rg-adcodicem -n adcodicem.dev \
     --query "signingKeys[?delegationSignerInfo].delegationSignerInfo" -o json
   ```

   Key tag, algorithm 13, digest type 2 and its digest. Before ever leaving Azure
   DNS, remove the DS at OVH and wait for it to expire, as the move here did.

## Working on it

```bash
pre-commit install
az bicep lint --file infra/main.bicep
az bicep build-params --file infra/main.bicepparam --stdout > /dev/null
```

Pull request titles are Conventional Commits; they become the squash commit on
`main`.

## License

The code is under the [MIT license](LICENSE).
