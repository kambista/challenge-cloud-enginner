output "cluster_name" {
  description = "Name of the regional GKE Autopilot cluster."
  value       = google_container_cluster.this.name
}

output "cluster_location" {
  description = "Location of the GKE cluster."
  value       = google_container_cluster.this.location
}

output "cluster_endpoint" {
  description = "Control-plane endpoint. Treat as sensitive operational information."
  value       = google_container_cluster.this.endpoint
  sensitive   = true
}

output "workload_identity_pool" {
  description = "Workload Identity pool configured for this project."
  value       = google_container_cluster.this.workload_identity_config[0].workload_pool
}
