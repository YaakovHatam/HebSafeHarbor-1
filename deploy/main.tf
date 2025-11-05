terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

# 1. Enable the necessary APIs
resource "google_project_service" "apis" {
  for_each = toset([
    "run.googleapis.com",             # Google Cloud Run API
    "artifactregistry.googleapis.com", # Artifact Registry API (to pull images)
    "iam.googleapis.com"              # IAM API (to manage permissions)
  ])
  service            = each.key
  disable_on_destroy = false
}

# 2. Create a dedicated Service Account for the 'demo' service
# This gives the 'demo' service a unique identity for security.
resource "google_service_account" "demo_sa" {
  account_id   = "demo-service-account"
  display_name = "Demo Service Account"
  depends_on = [
    google_project_service.apis
  ]
}

# 3. Deploy the 'server' service
resource "google_cloud_run_v2_service" "server" {
  name     = "server"
  location = var.gcp_region
  # Ingress is 'INTERNAL_ONLY' - it cannot be accessed from the public internet.
  ingress = "INGRESS_TRAFFIC_INTERNAL_ONLY"

  template {
    containers {
      image = var.server_image_url
      ports {
        container_port = 8000 # The port your server app listens on
      }
    }
  }

  depends_on = [
    google_project_service.apis
  ]
}

# 4. Deploy the 'demo' service
resource "google_cloud_run_v2_service" "demo" {
  name     = "demo"
  location = var.gcp_region
  # Ingress is 'ALL' - this service will be public.
  ingress = "INGRESS_TRAFFIC_ALL"

  template {
    # Run this service using the dedicated service account
    service_account = google_service_account.demo_sa.email

    containers {
      image = var.demo_image_url
      env {
        name = "HSH_SERVER"
        # Pass the secure URL of the 'server' service as an env var.
        # Cloud Run services can call each other using their '.uri'
        value = google_cloud_run_v2_service.server.uri
      }
    }
  }

  depends_on = [
    google_project_service.apis
  ]
}

# 5. Grant the 'demo' service's identity ('demo_sa') permission
# to invoke the 'server' service.
resource "google_cloud_run_v2_service_iam_member" "server_invoker" {
  project  = google_cloud_run_v2_service.server.project
  location = google_cloud_run_v2_service.server.location
  name     = google_cloud_run_v2_service.server.name 
  role     = "roles/run.invoker"
  member   = google_service_account.demo_sa.member
}

# 6. Make the 'demo' service publicly accessible
# 'allUsers' is a special member name for public access.
resource "google_cloud_run_v2_service_iam_member" "demo_public_invoker" {
  project  = google_cloud_run_v2_service.demo.project
  location = google_cloud_run_v2_service.demo.location
  name     = google_cloud_run_v2_service.demo.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
