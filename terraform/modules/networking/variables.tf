variable "project_id" {
  description = "Google Cloud project ID where the dedicated network will be created."
  type        = string

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id must not be empty."
  }
}

variable "region" {
  description = "Region for the dedicated subnet and regional network resources."
  type        = string
}

variable "network_name" {
  description = "Name of the dedicated custom-mode VPC."
  type        = string
}

variable "subnetwork_name" {
  description = "Name of the dedicated regional subnet."
  type        = string
}

variable "router_name" {
  description = "Name of the Cloud Router."
  type        = string
}

variable "nat_name" {
  description = "Name of the Cloud NAT configuration."
  type        = string
}

variable "primary_ipv4_cidr" {
  description = "Primary IPv4 CIDR for the regional subnet."
  type        = string
}

variable "pods_ipv4_cidr" {
  description = "Secondary IPv4 CIDR allocated to GKE Pods."
  type        = string
}

variable "services_ipv4_cidr" {
  description = "Secondary IPv4 CIDR allocated to Kubernetes Services."
  type        = string
}

variable "pods_secondary_range_name" {
  description = "Name of the subnet secondary range for GKE Pods."
  type        = string
  default     = "pods002"
}

variable "services_secondary_range_name" {
  description = "Name of the subnet secondary range for Kubernetes Services."
  type        = string
  default     = "services002"
}

variable "psc_endpoint_name" {
  description = "Name of the regional Private Service Connect forwarding rule."
  type        = string
  default     = "psc002-endpoint"
}

variable "psc_endpoint_address_name" {
  description = "Name of the reserved internal address for the PSC endpoint."
  type        = string
  default     = "psc002-ip"
}

variable "psc_service_attachment" {
  description = "MongoDB Atlas GCP service attachment URI. Leave null until Atlas provides it."
  type        = string
  default     = null
  nullable    = true
}
