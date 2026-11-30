data "google_project" "this" {
  project_id = var.project_id
}

resource "google_secret_manager_secret" "mongo_uri" {
  project   = var.project_id
  secret_id = var.mongo_uri_secret_id

  replication {
    auto {}
  }

  labels = {
    application = "quotes-api"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "platform"
  }
}

locals {
  gke_workload_principal = "principal://iam.googleapis.com/projects/${data.google_project.this.number}/locations/global/workloadIdentityPools/${var.project_id}.svc.id.goog/subject/ns/${var.kubernetes_namespace}/sa/${var.kubernetes_service_account}"
}

resource "google_secret_manager_secret_iam_member" "quotes_api_accessor" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.mongo_uri.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = local.gke_workload_principal
}

resource "google_iam_workload_identity_pool" "github_actions" {
  project                   = var.project_id
  workload_identity_pool_id = var.github_pool_id
  display_name              = "GitHub Actions"
  description               = "OIDC identity pool for repository deployments."
}

resource "google_iam_workload_identity_pool_provider" "github_actions" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github_actions.workload_identity_pool_id
  workload_identity_pool_provider_id = var.github_provider_id
  display_name                       = "GitHub Actions OIDC"
  description                        = "Trust only the configured repository and branch."

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository"          = "assertion.repository"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
    "attribute.ref"                 = "assertion.ref"
  }

  attribute_condition = "assertion.repository_owner_id == \"${var.github_repository_owner_id}\" && assertion.repository == \"${var.github_repository}\" && assertion.ref == \"refs/heads/${var.github_branch}\" && assertion.ref_type == \"branch\""

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "github_deployer" {
  project      = var.project_id
  account_id   = var.github_service_account_id
  display_name = "GitHub Actions deployer"
  description  = "Federated identity for CI/CD deployments."
}

resource "google_service_account_iam_member" "github_actions_wif" {
  service_account_id = google_service_account.github_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github_actions.name}/attribute.repository/${var.github_repository}"
}

resource "google_project_iam_member" "github_container_developer" {
  project = var.project_id
  role    = "roles/container.developer"
  member  = "serviceAccount:${google_service_account.github_deployer.email}"
}
