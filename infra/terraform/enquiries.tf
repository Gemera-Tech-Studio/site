# The enquiries service (backend/enquiries): stores what a visitor of the
# GTS site leaves (an email address or the contact form). Reached only
# through Hosting's `/api/enquiries` rewrite.

variable "enquiries_image" {
  description = "Image digest or tag for the enquiries service. Set by deploy_enquiries.sh in images.auto.tfvars — never omit it, or Terraform resets it to the default."
  type        = string
  default     = ""
}

variable "enquiry_sources" {
  description = "Form slugs allowed to submit enquiries (the site's EnquiryClient sources)."
  type        = list(string)
  default     = ["gts-home", "gts-contact"]
}

resource "google_service_account" "enquiries" {
  account_id   = "enquiries"
  display_name = "enquiries service"
  description  = "Writes the enquiries collection in Firestore; nothing else."
}

resource "google_project_iam_member" "enquiries_firestore" {
  project = var.project
  role    = "roles/datastore.user"
  member  = "serviceAccount:${google_service_account.enquiries.email}"
}

resource "google_cloud_run_v2_service" "enquiries" {
  count = var.enquiries_image == "" ? 0 : 1

  name                = "enquiries"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false
  labels              = merge(local.labels, { service = "enquiries" })

  template {
    service_account = google_service_account.enquiries.email
    labels          = merge(local.labels, { service = "enquiries" })
    # A contact form: no warm instance, and a hard ceiling on spend.
    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }
    max_instance_request_concurrency = 40
    timeout                          = "10s"

    containers {
      image = var.enquiries_image
      resources {
        limits   = { cpu = "1", memory = "256Mi" }
        cpu_idle = true
      }
      env {
        name  = "GOOGLE_CLOUD_PROJECT"
        value = var.project
      }
      env {
        name  = "ALLOWED_SOURCES"
        value = join(",", var.enquiry_sources)
      }
      startup_probe {
        tcp_socket { port = 8080 }
      }
    }
  }

  depends_on = [google_project_service.apis, google_firestore_database.default]
}

# Hosting calls the service as an anonymous client, so it must be public. The
# service itself accepts only one route, validated and rate limited.
resource "google_cloud_run_v2_service_iam_member" "enquiries_public" {
  count    = length(google_cloud_run_v2_service.enquiries)
  name     = google_cloud_run_v2_service.enquiries[0].name
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}

output "enquiries_url" {
  value = try(google_cloud_run_v2_service.enquiries[0].uri, null)
}
