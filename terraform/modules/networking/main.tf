resource "google_compute_network" "this" {
  name                    = var.network_name
  project                 = var.project_id
  description             = "Dedicated custom-mode VPC for application workloads."
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
}

resource "google_compute_subnetwork" "this" {
  name                     = var.subnetwork_name
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.this.id
  ip_cidr_range            = var.primary_ipv4_cidr
  private_ip_google_access = true
  stack_type               = "IPV4_ONLY"

  secondary_ip_range {
    range_name    = var.pods_secondary_range_name
    ip_cidr_range = var.pods_ipv4_cidr
  }

  secondary_ip_range {
    range_name    = var.services_secondary_range_name
    ip_cidr_range = var.services_ipv4_cidr
  }

  log_config {
    aggregation_interval = "INTERVAL_1_MIN"
    flow_sampling        = 0.5
    metadata             = "EXCLUDE_ALL_METADATA"
  }

  description = "Regional subnet for private application workloads."
}

resource "google_compute_router" "this" {
  name    = var.router_name
  project = var.project_id
  region  = var.region
  network = google_compute_network.this.id
}

resource "google_compute_router_nat" "this" {
  name                               = var.nat_name
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.this.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# Reserve the regional consumer endpoint IP; create the forwarding rule only
# after the Atlas service attachment URI is available.
resource "google_compute_address" "atlas_psc" {
  name         = var.psc_endpoint_address_name
  project      = var.project_id
  region       = var.region
  address_type = "INTERNAL"
  purpose      = "GCE_ENDPOINT"
  subnetwork   = google_compute_subnetwork.this.id

  labels = {
    application = "quotes-api"
    component   = "psc"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "platform"
  }
}

resource "google_compute_forwarding_rule" "atlas_psc" {
  count = var.psc_service_attachment == null ? 0 : 1

  name                    = var.psc_endpoint_name
  project                 = var.project_id
  region                  = var.region
  network                 = google_compute_network.this.id
  subnetwork              = google_compute_subnetwork.this.id
  ip_address              = google_compute_address.atlas_psc.id
  target                  = var.psc_service_attachment
  load_balancing_scheme   = ""
  allow_psc_global_access = false
}
