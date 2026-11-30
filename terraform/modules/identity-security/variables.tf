variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "mongo_uri_secret_id" {
  description = "Secret Manager secret ID for the MongoDB connection URI."
  type        = string
  default     = "secret002"
}

variable "kubernetes_namespace" {
  description = "Namespace of the quotes-api workload."
  type        = string
  default     = "quotes"
}

variable "kubernetes_service_account" {
  description = "Kubernetes ServiceAccount used by quotes-api."
  type        = string
  default     = "quotes-api"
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
  description = "Only this branch is trusted for GitHub Actions federation."
  type        = string
  default     = "feature/kambista-platform"
}

variable "github_pool_id" {
  description = "Workload Identity Pool ID for GitHub Actions."
  type        = string
  default     = "wif-pool002"
}

variable "github_provider_id" {
  description = "OIDC provider ID for GitHub Actions."
  type        = string
  default     = "wif-provider002"
}

variable "github_service_account_id" {
  description = "Google service account ID used by GitHub Actions."
  type        = string
  default     = "sa-deployer002"
}
