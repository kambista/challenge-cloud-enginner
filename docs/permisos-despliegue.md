# GCP permissions preflight — manlab01

## Verified project access

The active account used for this deployment is `jorge.rodriguez@gmail.com`.

Verified on 2026-11-29:

- Project: `manlab01`
- Project number: `471625809498`
- Billing: enabled (billing account linked; budget-management permissions have not been verified)
- Project IAM role for the active user: `roles/owner`
- The Cloud Resource Manager `testIamPermissions` API returned all 13 requested permissions below.

Permissions confirmed:

- `resourcemanager.projects.setIamPolicy`
- `iam.workloadIdentityPools.create`
- `iam.workloadIdentityPoolProviders.create`
- `iam.serviceAccounts.create`
- `iam.serviceAccounts.setIamPolicy`
- `compute.networks.create`
- `compute.subnetworks.create`
- `compute.forwardingRules.create`
- `container.clusters.create`
- `artifactregistry.repositories.create`
- `secretmanager.secrets.create`
- `monitoring.dashboards.create`
- `monitoring.alertPolicies.create`

## Recheck permissions

The gcloud CLI command `gcloud projects test-iam-permissions` is not available in the installed CLI version. Use the REST API instead:

~~~bash
gcloud config set project manlab01

curl -X POST \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  -d '{
    "permissions": [
      "resourcemanager.projects.setIamPolicy",
      "iam.workloadIdentityPools.create",
      "iam.workloadIdentityPoolProviders.create",
      "iam.serviceAccounts.create",
      "iam.serviceAccounts.setIamPolicy",
      "compute.networks.create",
      "compute.subnetworks.create",
      "compute.forwardingRules.create",
      "container.clusters.create",
      "artifactregistry.repositories.create",
      "secretmanager.secrets.create",
      "monitoring.dashboards.create",
      "monitoring.alertPolicies.create"
    ]
  }' \
  "https://cloudresourcemanager.googleapis.com/v1/projects/manlab01:testIamPermissions"
~~~

The API returns only the permissions granted to the caller on the project.

## Safety

- Terraform target project is `manlab01`.
- Do not modify the existing `vpc001`, its subnets, routes, Cloud Router/NAT, peering range, or public IP addresses.
- The new dedicated VPC is `vpc002` in `us-central1`.
- Review the full Terraform plan and billing impact before applying.
- Never run an unreviewed `terraform destroy`. Any cleanup must use a reviewed saved plan and target only resources owned by this Terraform state.
- The user has project Owner access; do not add redundant project-wide IAM roles.

## Billing

Project billing is enabled. Access to the billing account's budgets and remaining promotional credits has not yet been verified. Confirm budget visibility and estimate costs before provisioning GKE Autopilot, Cloud NAT, PSC and the external Gateway.
