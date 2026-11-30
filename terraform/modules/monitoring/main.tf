resource "google_monitoring_notification_channel" "email" {
  project      = var.project_id
  display_name = "email-alerts002"
  type         = "email"
  enabled      = true

  labels = {
    email_address = var.notification_email
  }

  user_labels = {
    application = "quotes-api"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "platform"
  }
}

resource "google_monitoring_dashboard" "quotes_api" {
  project = var.project_id

  dashboard_json = jsonencode({
    displayName = "quotes-api — GKE"
    gridLayout = {
      columns = 2
      widgets = [
        {
          title = "CPU usage by pod"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "resource.type=\"k8s_container\" AND resource.labels.namespace_name=\"${var.kubernetes_namespace}\" AND metric.type=\"kubernetes.io/container/cpu/core_usage_time\""
                  aggregation = {
                    alignmentPeriod    = "60s"
                    perSeriesAligner   = "ALIGN_RATE"
                    crossSeriesReducer = "REDUCE_SUM"
                    groupByFields      = ["resource.labels.pod_name"]
                  }
                }
              }
              plotType = "LINE"
            }]
            yAxis = {
              label = "CPU cores"
              scale = "LINEAR"
            }
          }
        },
        {
          title = "Memory used by pod"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "resource.type=\"k8s_container\" AND resource.labels.namespace_name=\"${var.kubernetes_namespace}\" AND metric.type=\"kubernetes.io/container/memory/used_bytes\""
                  aggregation = {
                    alignmentPeriod    = "60s"
                    perSeriesAligner   = "ALIGN_MEAN"
                    crossSeriesReducer = "REDUCE_MAX"
                    groupByFields      = ["resource.labels.pod_name"]
                  }
                }
              }
              plotType = "LINE"
            }]
            yAxis = {
              label = "Bytes"
              scale = "LINEAR"
            }
          }
        },
        {
          title = "Container restarts by pod"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "resource.type=\"k8s_container\" AND resource.labels.namespace_name=\"${var.kubernetes_namespace}\" AND metric.type=\"kubernetes.io/container/restart_count\""
                  aggregation = {
                    alignmentPeriod    = "300s"
                    perSeriesAligner   = "ALIGN_DELTA"
                    crossSeriesReducer = "REDUCE_SUM"
                    groupByFields      = ["resource.labels.pod_name"]
                  }
                }
              }
              plotType = "STACKED_BAR"
            }]
            yAxis = {
              label = "Restarts"
              scale = "LINEAR"
            }
          }
        }
      ]
    }
  })
}

resource "google_monitoring_alert_policy" "container_restarts" {
  project      = var.project_id
  display_name = "quotes-api — repeated container restarts"
  combiner     = "OR"
  enabled      = true

  notification_channels = [
    google_monitoring_notification_channel.email.name
  ]

  conditions {
    display_name = "More than two container restarts in five minutes"

    condition_threshold {
      filter          = "resource.type = \"k8s_container\" AND resource.labels.namespace_name = \"${var.kubernetes_namespace}\" AND metric.type = \"kubernetes.io/container/restart_count\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 2

      aggregations {
        alignment_period     = "300s"
        per_series_aligner   = "ALIGN_DELTA"
        cross_series_reducer = "REDUCE_SUM"
        group_by_fields      = ["resource.labels.pod_name", "resource.labels.container_name"]
      }

      trigger {
        count = 1
      }
    }
  }

  documentation {
    mime_type = "text/markdown"
    content   = "Investigar reinicios repetidos de contenedores en el namespace ${var.kubernetes_namespace}. Revisar kubectl get pods, eventos y logs previos del contenedor."
  }

  alert_strategy {
    auto_close = "604800s"
  }

  user_labels = {
    application = "quotes-api"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "platform"
  }
}
