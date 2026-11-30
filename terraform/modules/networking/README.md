# Networking module

Creates an isolated custom-mode VPC and one regional subnet for application workloads.

## Scope

- Custom-mode VPC with automatic subnet creation disabled.
- Regional subnet in us-central1 with Private Google Access.
- Separate secondary IPv4 ranges for GKE Pods and Services.
- VPC Flow Logs with one-minute aggregation, 50% sampling and metadata excluded.
- Cloud Router `router002` and Cloud NAT `nat002`.
- Reserved regional internal PSC endpoint address `psc002-ip`.
- Conditional PSC forwarding rule `psc002-endpoint`, created only when the Atlas service attachment URI is supplied.

The module does not create firewall rules or modify any pre-existing VPC, route, peering, router, NAT or address.

## Inputs

| Variable | Description |
|---|---|
| `project_id` | Target Google Cloud project ID |
| `region` | Region for regional network resources |
| `network_name` | New dedicated VPC name; default root value: `vpc002` |
| `subnetwork_name` | New regional subnet name; default root value: `subnet002` |
| `router_name` | Cloud Router name; default root value: `router002` |
| `nat_name` | Cloud NAT name; default root value: `nat002` |
| `primary_ipv4_cidr` | Primary subnet CIDR |
| `pods_ipv4_cidr` | Secondary CIDR for GKE Pods |
| `services_ipv4_cidr` | Secondary CIDR for Kubernetes Services |
| `pods_secondary_range_name` | Pods range name (default: `pods002`) |
| `services_secondary_range_name` | Services range name (default: `services002`) |
| `psc_service_attachment` | Atlas service attachment URI; null until Atlas endpoint service is ready |

## CIDR safety

CIDRs are explicit inputs. The proposed ranges `10.40.0.0/20`, `10.48.0.0/18`, `10.44.0.0/20` and control-plane `172.16.0.0/28` do not overlap one another or the inventoried ranges in existing VPC `vpc001`. Before apply, validate corporate networks, VPN/Interconnect routes and any future peering or service networking ranges.

## Example

~~~hcl
module "networking" {
  source = "../../modules/networking"

  project_id        = var.project_id
  region            = var.region
  network_name      = "vpc002"
  subnetwork_name   = "subnet002"
  router_name       = "router002"
  nat_name          = "nat002"
  primary_ipv4_cidr = var.primary_ipv4_cidr
  pods_ipv4_cidr    = var.pods_ipv4_cidr
  services_ipv4_cidr = var.services_ipv4_cidr
}
~~~

## Safety and cost

Cloud NAT and VPC Flow Logs can generate charges. Review the complete plan and estimated logging ingestion before applying. Do not import, adopt, rename, or delete pre-existing project resources.
