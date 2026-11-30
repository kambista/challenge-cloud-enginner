locals {
  required_apis = toset(concat(
    [
      "artifactregistry.googleapis.com",
      "cloudresourcemanager.googleapis.com",
      "compute.googleapis.com",
      "container.googleapis.com",
      "iam.googleapis.com",
      "iamcredentials.googleapis.com",
      "logging.googleapis.com",
      "monitoring.googleapis.com",
      "secretmanager.googleapis.com",
      "serviceusage.googleapis.com",
      "sts.googleapis.com"
    ],
    var.enable_project_budget ? ["cloudbilling.googleapis.com"] : []
  ))
}

resource "google_project_service" "required" {
  for_each = local.required_apis

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

module "networking" {
  source = "./modules/networking"

  project_id             = var.project_id
  region                 = var.region
  network_name           = var.network_name
  subnetwork_name        = var.subnetwork_name
  router_name            = var.router_name
  nat_name               = var.nat_name
  primary_ipv4_cidr      = var.primary_ipv4_cidr
  pods_ipv4_cidr         = var.pods_ipv4_cidr
  services_ipv4_cidr     = var.services_ipv4_cidr
  psc_service_attachment = var.psc_service_attachment

  depends_on = [google_project_service.required]
}

module "gke_autopilot" {
  source = "./modules/gke-autopilot"

  project_id                    = var.project_id
  region                        = var.region
  cluster_name                  = var.cluster_name
  network_self_link             = module.networking.network_self_link
  subnetwork_self_link          = module.networking.subnetwork_self_link
  pods_secondary_range_name     = module.networking.pods_secondary_range_name
  services_secondary_range_name = module.networking.services_secondary_range_name
  master_ipv4_cidr              = var.master_ipv4_cidr
  deletion_protection           = var.cluster_deletion_protection

  depends_on = [module.networking]
}

module "identity_security" {
  source = "./modules/identity-security"

  project_id = var.project_id

  kubernetes_namespace       = "quotes"
  kubernetes_service_account = "quotes-api"

  github_repository          = var.github_repository
  github_repository_owner_id = var.github_repository_owner_id
  github_branch              = var.github_branch

  # GKE creates the project Workload Identity pool when the cluster is created.
  # Wait for GKE before granting the Kubernetes workload access to Secret Manager.
  depends_on = [module.gke_autopilot]
}

module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id                           = var.project_id
  region                               = var.region
  github_actions_service_account_email = module.identity_security.github_actions_service_account_email
}

module "monitoring" {
  source = "./modules/monitoring"

  project_id           = var.project_id
  kubernetes_namespace = "quotes"
  notification_email   = var.notification_email

  depends_on = [module.gke_autopilot]
}

module "public_edge" {
  source = "./modules/public-edge"

  project_id = var.project_id

  depends_on = [google_project_service.required]
}

data "google_project" "billing" {
  project_id = var.project_id

  depends_on = [google_project_service.required]
}

resource "google_billing_budget" "project" {
  count    = var.enable_project_budget ? 1 : 0
  provider = google.billing

  billing_account = var.billing_account_id
  display_name    = "budget002"

  budget_filter {
    projects = ["projects/${data.google_project.billing.number}"]
  }

  amount {
    specified_amount {
      currency_code = var.billing_currency_code
      units         = var.monthly_budget_amount_units
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }

  threshold_rules {
    threshold_percent = 0.8
  }

  threshold_rules {
    threshold_percent = 0.9
  }

  threshold_rules {
    threshold_percent = 1.0
  }

  all_updates_rule {
    monitoring_notification_channels = [
      module.monitoring.notification_channel_name
    ]
    disable_default_iam_recipients = true
  }
}
