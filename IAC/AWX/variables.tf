variable "k8s_host" {
  description = "Kubernetes API server endpoint"
  type        = string
}

variable "k8s_token" {
  description = "Bearer token for authentication"
  type        = string
  sensitive   = true
}

variable "awx_namespace" {
  description = "Namespace to deploy AWX"
  type        = string
  default     = "awx"
}
