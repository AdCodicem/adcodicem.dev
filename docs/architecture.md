# Architecture

AdCodicem's personal site at `www.adcodicem.dev`. Its stack is not chosen yet; this repository
already holds the infrastructure the site will be served from.

## What a visitor reaches

```mermaid
flowchart LR
  visitor(["Visitor"])
  subgraph rg["rg-adcodicem (Azure)"]
    zone["Azure DNS zone<br/>adcodicem.dev"]
    swa["Static web app<br/>stapp-adcodicem · Free plan"]
  end
  ovh["OVH MX Plan<br/>mail"]
  other["Another app<br/>(future subdomain)"]

  visitor -- "adcodicem.dev / www.adcodicem.dev" --> zone
  zone -- "apex: alias A record" --> swa
  zone -- "www: CNAME" --> swa
  zone -- "MX, SPF" --> ovh
  zone -. "&lt;name&gt;: CNAME" .-> other
```

- `www.adcodicem.dev` is the static web app's default domain; the apex points to it through an
  Azure DNS alias record.
- The Free plan allows two custom domains, taken by the apex and `www`: a subdomain served by
  another app is only a record of the zone, never a custom domain of the static web app.
- Mail stays at OVH: its MX and SPF records are copied into the Azure zone. The domain's
  registration stays at OVH too, which delegates it to the zone's name servers.

## What the platform provides

The resource group, the identities, the budget (5 €/month) and Log Analytics come from the
platform repository `AdCodicem/infra`; `infra/` here holds only the site's own resources.

```mermaid
flowchart LR
  subgraph platform["AdCodicem/infra"]
    rg["rg-adcodicem"]
    deploy["id-adcodicem-deploy<br/>Contributor on rg-adcodicem"]
    plan["id-adcodicem-plan<br/>Reader + what-if"]
  end
  subgraph here["AdCodicem/adcodicem.dev"]
    pr["Pull request<br/>ci.yml: bicep lint, what-if"]
    dispatch["Dispatch from main, approved in production<br/>deploy.yml: stack adcodicem"]
  end
  pr -- "OIDC, subject pull_request" --> plan
  dispatch -- "OIDC, subject environment:production" --> deploy
  deploy --> rg
  plan -. "read" .-> rg
```

A merge deploys nothing: `deploy.yml` runs only when dispatched from `main`, and its job that
holds the deploy identity waits for the maintainer's approval in the `production` environment
(ADR 0002).
