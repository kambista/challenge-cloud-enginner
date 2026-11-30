variable "project_id" {
  description = "Google Cloud project ID for the GKE cluster."
  type        = string
}

variable "region" {
  description = "Region for the regional Autopilot cluster."
  type        = string
}

variable "cluster_name" {
  description = "Name of the GKE Autopilot cluster."
  type        = string
  default     = "gke002"
}

variable "network_self_link" {
  description = "Self link of the dedicated VPC."
  type        = string
}

variable "subnetwork_self_link" {
  description = "Self link of the dedicated subnet."
  type        = string
}

variable "pods_secondary_range_name" {
  description = "Subnet secondary range name allocated to GKE Pods."
  type        = string
}

variable "services_secondary_range_name" {
  description = "Subnet secondary range name allocated to Kubernetes Services."
  type        = string
}

variable "master_ipv4_cidr" {
  description = "Dedicated /28 control-plane range. Must be checked for overlap before provisioning."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.master_ipv4_cidr)) && tonumber(split("/", var.master_ipv4_cidr)[1]) == 28
    error_message = "master_ipv4_cidr must be a valid IPv4 /28 CIDR."
  }
}

variable "deletion_protection" {
  description = "Protect the GKE cluster from accidental deletion."
  type        = bool
  default     = true
}
