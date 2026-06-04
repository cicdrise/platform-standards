# GCP Networking Module
# Creates VPC network and private subnetworks

resource "google_compute_network" "this" {
  name                    = "${var.project}-${var.environment}-vpc"
  auto_create_subnetworks = false
  project                 = var.project_id
}

resource "google_compute_subnetwork" "private" {
  for_each = var.private_subnets

  name                     = "${var.project}-${var.environment}-subnet-${each.key}"
  ip_cidr_range            = each.value.cidr
  region                   = each.value.region
  network                  = google_compute_network.this.id
  project                  = var.project_id
  private_ip_google_access = true
}
