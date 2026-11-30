variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "gateway_ip_name" {
  description = "Global static IPv4 address name for the external GKE Gateway."
  type        = string
  default     = "ip002"
}

variable "certificate_name" {
  description = "Google-managed global SSL certificate name for the GKE Gateway."
  type        = string
  default     = "cert002"
}

variable "cloud_armor_policy_name" {
  description = "Global Cloud Armor backend security policy name."
  type        = string
  default     = "armor002"
}
