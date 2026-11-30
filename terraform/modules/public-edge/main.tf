resource "google_compute_global_address" "gateway" {
  project      = var.project_id
  name         = var.gateway_ip_name
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
}

locals {
  gateway_hostname = "${google_compute_global_address.gateway.address}.sslip.io"
}

resource "google_compute_managed_ssl_certificate" "gateway" {
  project = var.project_id
  name    = var.certificate_name

  managed {
    domains = [local.gateway_hostname]
  }
}

# Global Cloud Armor backend security policy for the GKE Gateway.
# The policy is attached to the nginx Service by a GCPBackendPolicy manifest.
resource "google_compute_security_policy" "gateway" {
  project     = var.project_id
  name        = var.cloud_armor_policy_name
  type        = "CLOUD_ARMOR"
  description = "Global WAF policy for the public application Gateway."

  rule {
    action      = "deny(403)"
    priority    = 1000
    description = "Block OWASP CRS 4.22 SQL injection and XSS signatures at sensitivity 1."

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('sqli-v422-stable', {'sensitivity': 1}) || evaluatePreconfiguredWaf('xss-v422-stable', {'sensitivity': 1})"
      }
    }
  }

  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow for requests not matched by higher-priority security rules."

    match {
      versioned_expr = "SRC_IPS_V1"

      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
