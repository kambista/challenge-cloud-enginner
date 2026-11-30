output "mongo_uri_secret_id" {
  description = "Secret Manager secret ID. No secret value is managed by Terraform."
  value       = google_secret_manager_secret.mongo_uri.secret_id
}

output "mongo_uri_secret_resource_name" {
  description = "Secret Manager resource name for the MongoDB URI."
  value       = google_secret_manager_secret.mongo_uri.name
}

output "github_actions_service_account_email" {
  description = "Federated service account email for GitHub Actions."
  value       = google_service_account.github_deployer.email
}

output "github_workload_identity_provider" {
  description = "Full Workload Identity Provider resource name for GitHub Actions."
  value       = google_iam_workload_identity_pool_provider.github_actions.name
}

output "github_workload_identity_pool_name" {
  description = "Full Workload Identity Pool resource name."
  value       = google_iam_workload_identity_pool.github_actions.name
}
