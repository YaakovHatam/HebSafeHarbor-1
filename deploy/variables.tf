variable "gcp_project_id" {
  description = "The GCP Project ID."
  type        = string
  default     = "data-test-404510"
}

variable "gcp_region" {
  description = "The GCP region to deploy services in."
  type        = string
  default     = "europe-north2"
}

variable "artifact_registry_repo" {
  description = "The name of the Artifact Registry repository."
  type        = string
  default     = "ner-docker-repo"
}

variable "server_image_url" {
  description = "The full URL to the 'server' container image in Artifact Registry."
  type        = string
  # This default is constructed from your provided info.
  # Assumes the image is tagged 'server:latest'.
  default = "europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/server:latest"
}

variable "demo_image_url" {
  description = "The full URL to the 'demo' container image in Artifact Registry."
  type        = string
  # This default is constructed from your provided info.
  # Assumes the image is tagged 'demo:latest'.
  default = "europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/demo:latest"
}
