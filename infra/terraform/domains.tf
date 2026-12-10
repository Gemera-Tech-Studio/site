# Custom domains on the project's default Hosting site. Empty until the
# operator picks a domain (DECISIONS_NEEDED.md). The first entry is the apex;
# any others redirect to it (e.g. ["gemera.example", "www.gemera.example"]).
# The DNS records each needs are in the `required_dns` output.

variable "domains" {
  description = "Custom domains for the site; the first is primary, the rest redirect to it."
  type        = list(string)
  default     = []
}

variable "hosting_site" {
  description = "Firebase Hosting site id. Defaults to the project's default site (the project id)."
  type        = string
  default     = ""
}

locals {
  hosting_site = var.hosting_site == "" ? var.project : var.hosting_site
}

resource "google_firebase_hosting_custom_domain" "domains" {
  provider              = google-beta
  for_each              = { for i, d in var.domains : d => i }
  site_id               = local.hosting_site
  custom_domain         = each.key
  redirect_target       = each.value == 0 ? null : var.domains[0]
  wait_dns_verification = false
  depends_on            = [google_project_service.apis]
}

output "required_dns" {
  value = {
    for d in google_firebase_hosting_custom_domain.domains :
    d.custom_domain => [
      for u in d.required_dns_updates : {
        desired    = [for s in u.desired : s.records]
        discovered = [for s in u.discovered : s.records]
      }
    ]
  }
}
