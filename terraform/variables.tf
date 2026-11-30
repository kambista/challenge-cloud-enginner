variable "project_id" {
  description = "Google Cloud project ID for the deployment."
  type        = string
  default     = "manlab01"
}

variable "region" {
  description = "Google Cloud region for deployment resources."
  type        = string
  default     = "us-central1"
}

variable "network_name" {
  description = "Name of the dedicated custom-mode VPC."
  type        = string
  default     = "vpc002"
}

variable "subnetwork_name" {
  description = "Name of the dedicated regional subnet."
  type        = string
  default     = "subnet002"
}

variable "router_name" {
  description = "Name of the Cloud Router for the dedicated VPC."
  type        = string
  default     = "router002"
}

variable "nat_name" {
  description = "Name of the Cloud NAT configuration."
  type        = string
  default     = "nat002"
}

variable "primary_ipv4_cidr" {
  description = "Primary subnet CIDR. Confirm no overlap with connected or future networks before deployment."
  type        = string
}

variable "pods_ipv4_cidr" {
  description = "Secondary subnet CIDR for GKE Pods."
  type        = string
}

variable "services_ipv4_cidr" {
  description = "Secondary subnet CIDR for Kubernetes Services."
  type        = string
}

variable "cluster_name" {
  description = "Name of the regional GKE Autopilot cluster."
  type        = string
  default     = "gke002"
}

variable "master_ipv4_cidr" {
  description = "Dedicated /28 GKE control-plane range; confirm against connected and future networks."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository allowed to authenticate through OIDC."
  type        = string
  default     = "jorge2026/challenge-cloud-enginner"
}

variable "github_repository_owner_id" {
  description = "Immutable GitHub account ID for the repository owner."
  type        = string
  default     = "106209826"
}

variable "github_branch" {
  description = "Branch trusted for GitHub Actions federation."
  type        = string
  default     = "feature/kambista-platform"
}

variable "psc_service_attachment" {
  description = "MongoDB Atlas GCP service attachment URI in the configured region."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = var.psc_service_attachment == null || can(regex(
      "^projects/[^/]+/regions/${var.region}/serviceAttachments/[^/]+$",
      trimspace(var.psc_service_attachment)
    ))
    error_message = "psc_service_attachment must be a valid service attachment URI in the configured region."
  }
}

variable "notification_email" {
  description = "Email address that receives Cloud Monitoring alert notifications; set it in the ignored local terraform.tfvars."
  type        = string
}

variable "cluster_deletion_protection" {
  description = "Protect the GKE cluster from accidental deletion. Set false only for an approved teardown."
  type        = bool
  default     = true
}

variable "enable_project_budget" {
  description = "Create a project-scoped Cloud Billing budget after confirming billing currency and permissions."
  type        = bool
  default     = false
}

variable "billing_account_id" {
  description = "Billing account ID used for the project-scoped budget. Keep unset until the budget is enabled."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = !var.enable_project_budget || (var.billing_account_id != null && length(trimspace(var.billing_account_id)) > 0)
    error_message = "billing_account_id is required when enable_project_budget is true."
  }
}

variable "billing_currency_code" {
  description = "ISO 4217 billing currency code, confirmed from the billing account before enabling the budget."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = !var.enable_project_budget || (var.billing_currency_code != null && can(regex("^[A-Z]{3}$", var.billing_currency_code)))
    error_message = "Set billing_currency_code to the confirmed three-letter billing currency before enabling the budget."
  }
}

variable "monthly_budget_amount_units" {
  description = "Whole currency units for the monthly project budget. Use 450 only if the billing currency is PEN; otherwise set the equivalent of S/ 450."
  type        = string
  default     = "450"
}
