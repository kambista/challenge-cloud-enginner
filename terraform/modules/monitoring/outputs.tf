output "dashboard_id" {
  description = "Cloud Monitoring dashboard ID."
  value       = google_monitoring_dashboard.quotes_api.id
}

output "alert_policy_name" {
  description = "Cloud Monitoring alert policy resource name."
  value       = google_monitoring_alert_policy.container_restarts.name
}

output "notification_channel_name" {
  description = "Cloud Monitoring email notification channel resource name."
  value       = google_monitoring_notification_channel.email.name
}
