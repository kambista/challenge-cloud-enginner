output "network_name" {
  description = "Name of the dedicated VPC."
  value       = module.networking.network_name
}

output "network_self_link" {
  description = "Self link of the dedicated VPC."
  value       = module.networking.network_self_link
}

output "subnetwork_name" {
  description = "Name of the regional subnet."
  value       = module.networking.subnetwork_name
}

output "subnetwork_self_link" {
  description = "Self link of the regional subnet."
  value       = module.networking.subnetwork_self_link
}

output "gke_cluster_name" {
  description = "Name of the GKE Autopilot cluster."
  value       = module.gke_autopilot.cluster_name
}

output "gke_cluster_location" {
  description = "Region of the GKE cluster."
  value       = module.gke_autopilot.cluster_location
}

output "artifact_registry_url" {
  description = "Docker repository URL for application images."
  value       = module.artifact_registry.docker_repository_url
}

output "mongo_uri_secret_resource_name" {
  description = "Secret Manager resource name for the MongoDB URI."
  value       = module.identity_security.mongo_uri_secret_resource_name
}

output "github_actions_service_account_email" {
  description = "Federated service account email for GitHub Actions."
  value       = module.identity_security.github_actions_service_account_email
}

output "github_workload_identity_provider" {
  description = "Workload Identity Provider resource name for GitHub Actions."
  value       = module.identity_security.github_workload_identity_provider
}

output "atlas_psc_endpoint_ip" {
  description = "Reserved internal IP for the MongoDB Atlas PSC endpoint."
  value       = module.networking.atlas_psc_endpoint_ip
}

output "atlas_psc_forwarding_rule_name" {
  description = "PSC consumer forwarding rule name, null until the Atlas service attachment is configured."
  value       = module.networking.atlas_psc_forwarding_rule_name
}

output "atlas_psc_connection_status" {
  description = "Google Cloud PSC connection status for MongoDB Atlas. Must be ACCEPTED before application rollout."
  value       = module.networking.atlas_psc_connection_status
}

output "atlas_psc_connection_id" {
  description = "Google Cloud PSC connection ID for MongoDB Atlas."
  value       = module.networking.atlas_psc_connection_id
}

output "monitoring_dashboard_id" {
  description = "Cloud Monitoring dashboard ID for quotes-api."
  value       = module.monitoring.dashboard_id
}

output "monitoring_alert_policy_name" {
  description = "Cloud Monitoring alert policy for repeated container restarts."
  value       = module.monitoring.alert_policy_name
}

output "gateway_public_ip" {
  description = "Reserved global IPv4 address for the public GKE Gateway."
  value       = module.public_edge.gateway_ip
}

output "gateway_hostname" {
  description = "Public sslip.io hostname for the GKE Gateway."
  value       = module.public_edge.gateway_hostname
}

output "gateway_ssl_certificate_name" {
  description = "Google-managed SSL certificate attached by GKE Gateway."
  value       = module.public_edge.gateway_certificate_name
}

output "cloud_armor_policy_name" {
  description = "Global Cloud Armor backend security policy name for the public Gateway."
  value       = module.public_edge.cloud_armor_policy_name
}

output "monitoring_notification_channel_name" {
  description = "Cloud Monitoring email notification channel resource name."
  value       = module.monitoring.notification_channel_name
}

output "project_budget_name" {
  description = "Project-scoped Cloud Billing budget name; null until enable_project_budget is true."
  value       = var.enable_project_budget ? google_billing_budget.project[0].name : null
}
