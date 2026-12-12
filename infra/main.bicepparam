using 'main.bicep'

param domain = 'adcodicem.dev'
// West Europe takes no new Static Web Apps (RequestDisallowedByAzure, December 2026). On
// the Free plan the region only holds the resource: the content is served worldwide.
param staticWebAppLocation = 'eastus2'
param staticWebAppSku = 'Free'

// OVH delegates adcodicem.dev to the zone's name servers (2026-12-12).
param bindCustomDomain = true

// Mail stays at OVH (MX Plan): its records, read from the OVH zone on 2026-12-11.
// The OVH zone's `1|www…` TXT record (its old web redirection) is not kept.
param mxRecords = [
  {
    name: '@'
    ttl: 3600
    mxRecords: [
      { preference: 1, exchange: 'mx0.mail.ovh.net' }
      { preference: 5, exchange: 'mx1.mail.ovh.net' }
      { preference: 50, exchange: 'mx2.mail.ovh.net' }
      { preference: 100, exchange: 'mx3.mail.ovh.net' }
    ]
  }
]
param txtRecords = [
  {
    name: '@'
    ttl: 3600
    txtRecords: [
      { value: ['v=spf1 include:mx.ovh.com ~all'] }
    ]
  }
]
// The mail client hosts and autodiscovery OVH's zone publishes for MX Plan (read from
// public DNS on 2026-12-12). Its `ftp` record (the old web hosting) is not kept.
param cnameRecords = [
  { name: 'mail', ttl: 3600, cnameRecord: { cname: 'ssl0.ovh.net' } }
  { name: 'imap', ttl: 3600, cnameRecord: { cname: 'ssl0.ovh.net' } }
  { name: 'smtp', ttl: 3600, cnameRecord: { cname: 'ssl0.ovh.net' } }
  { name: 'pop3', ttl: 3600, cnameRecord: { cname: 'ssl0.ovh.net' } }
  { name: 'autodiscover', ttl: 3600, cnameRecord: { cname: 'mailconfig.ovh.net' } }
  { name: 'autoconfig', ttl: 3600, cnameRecord: { cname: 'mailconfig.ovh.net' } }
]
param srvRecords = [
  {
    name: '_autodiscover._tcp'
    ttl: 3600
    srvRecords: [
      { priority: 0, weight: 0, port: 443, target: 'mailconfig.ovh.net' }
    ]
  }
  {
    name: '_imaps._tcp'
    ttl: 3600
    srvRecords: [
      { priority: 0, weight: 0, port: 993, target: 'ssl0.ovh.net' }
    ]
  }
  {
    name: '_submission._tcp'
    ttl: 3600
    srvRecords: [
      { priority: 0, weight: 0, port: 465, target: 'ssl0.ovh.net' }
    ]
  }
]

param tags = {
  site: 'adcodicem'
  managedBy: 'AdCodicem/adcodicem.dev'
}
