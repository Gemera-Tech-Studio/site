# Everything the GTS site runs on, in one GCP/Firebase project: Firestore,
# the enquiries service, and Hosting's custom domains. The site itself is
# deployed with `firebase deploy --only hosting`, not here.
#
# The state bucket is given at init (see README, DEPLOY):
#   terraform init -backend-config="bucket=<project>-tfstate"

terraform {
  required_version = ">= 1.6"
  backend "gcs" {
    prefix = "gts-site"
  }
  required_providers {
    google      = { source = "hashicorp/google", version = "~> 7.0" }
    google-beta = { source = "hashicorp/google-beta", version = "~> 7.0" }
  }
}

variable "project" {
  description = "GCP / Firebase project id for the GTS site (set in terraform.tfvars)."
  type        = string
}

variable "region" {
  description = "Region for Firestore, Cloud Run and Artifact Registry."
  type        = string
  default     = "us-central1"
}

locals {
  labels = {
    owner      = "gts"
    app        = "gts-site"
    managed-by = "terraform"
  }
}

provider "google" {
  project = var.project
  region  = var.region
}

provider "google-beta" {
  project = var.project
  region  = var.region
}

# --- APIs -------------------------------------------------------------------

resource "google_project_service" "apis" {
  for_each = toset([
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "firebasehosting.googleapis.com",
    "firestore.googleapis.com",
    "run.googleapis.com",
  ])
  service            = each.value
  disable_on_destroy = false
}

# --- Firestore ---------------------------------------------------------------

# Clients never touch it: the rules deny everything, and only the service's
# own identity reads or writes. Colocated with Cloud Run.
resource "google_firestore_database" "default" {
  name                    = "(default)"
  location_id             = var.region
  type                    = "FIRESTORE_NATIVE"
  delete_protection_state = "DELETE_PROTECTION_ENABLED"
  deletion_policy         = "ABANDON"
  depends_on              = [google_project_service.apis]
}

# --- Images -----------------------------------------------------------------

resource "google_artifact_registry_repository" "services" {
  repository_id = "services"
  location      = var.region
  format        = "DOCKER"
  description   = "Container images for the GTS site's backend services"
  labels        = local.labels

  cleanup_policies {
    id     = "keep-recent"
    action = "KEEP"
    most_recent_versions {
      keep_count = 10
    }
  }
  cleanup_policies {
    id     = "delete-old"
    action = "DELETE"
    condition {
      older_than = "2592000s"
    }
  }
  depends_on = [google_project_service.apis]
}

# Cloud Build runs as the Compute Engine default service account in new
# projects; it needs to push images and write build logs.
data "google_project" "this" {}

resource "google_project_iam_member" "build_pushes_images" {
  for_each = toset([
    "roles/artifactregistry.writer",
    "roles/logging.logWriter",
    "roles/storage.objectViewer",
  ])
  project = var.project
  role    = each.value
  member  = "serviceAccount:${data.google_project.this.number}-compute@developer.gserviceaccount.com"
}
