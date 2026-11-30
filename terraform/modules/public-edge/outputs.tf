output "gateway_ip" {
  description = "Reserved global IPv4 address for the public GKE Gateway."
  value       = google_compute_global_address.gateway.address
}

output "gateway_hostname" {
  description = "sslip.io hostname resolving to the reserved Gateway IP."
  value       = local.gateway_hostname
}

output "gateway_certificate_name" {
  description = "Google-managed Compute Engine SSL certificate attached by GKE Gateway."
  value       = google_compute_managed_ssl_certificate.gateway.name
}

output "cloud_armor_policy_name" {
  description = "Global Cloud Armor backend security policy attached to the GKE nginx Service."
  value       = google_compute_security_policy.gateway.name
}
