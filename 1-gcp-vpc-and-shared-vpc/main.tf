# A custom-mode GLOBAL VPC. auto_create_subnetworks=false forces us to define every
# subnet ourselves (production pattern) instead of getting one auto subnet per region.
# Unlike an AWS VPC (one region), a GCP VPC spans every region in the project.
resource "google_compute_network" "api_vpc" {
  name                    = "api-vpc-${var.student}"
  auto_create_subnetworks = false
  routing_mode            = "GLOBAL"
  description             = "Global custom-mode VPC for the lesson; subnets are regional."
  project                 = var.project_id
}

# A regional subnet in the US region. A subnet is the regional slice of the global VPC;
# ip_cidr_range carves a private range that must not overlap other subnets.
resource "google_compute_subnetwork" "api_us" {
  name                     = "api-us-${var.student}"
  ip_cidr_range            = var.cidr_us
  region                   = var.region_us
  network                  = google_compute_network.api_vpc.id
  private_ip_google_access = true
  description              = "Regional subnet (US) of the global VPC."
  project                  = var.project_id
}

# A second regional subnet in Asia — same global VPC, different region. Cross-region
# traffic between these two subnets needs NO peering on GCP.
resource "google_compute_subnetwork" "api_asia" {
  name                     = "api-as-${var.student}"
  ip_cidr_range            = var.cidr_asia
  region                   = var.region_asia
  network                  = google_compute_network.api_vpc.id
  private_ip_google_access = true
  description              = "Regional subnet (Asia) of the same global VPC."
  project                  = var.project_id
}

# Allow SSH only from the IAP TCP-forwarding range, targeting instances tagged iap-ssh.
# No public IP is ever exposed; only Google's IAP proxy lives in 35.235.240.0/20.
resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "allow-iap-ssh-${var.student}"
  network   = google_compute_network.api_vpc.id
  direction = "INGRESS"
  priority  = 1000
  project   = var.project_id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["iap-ssh"]
}

# Allow internal traffic between the two subnets so cross-region ping works.
resource "google_compute_firewall" "allow_internal" {
  name      = "allow-internal-${var.student}"
  network   = google_compute_network.api_vpc.id
  direction = "INGRESS"
  priority  = 1000
  project   = var.project_id

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  source_ranges = [var.cidr_us, var.cidr_asia]
}

# Mark the project as a Shared VPC host so other projects can borrow its subnets.
resource "google_compute_shared_vpc_host_project" "host" {
  project = var.project_id
}

# Attach a service project to the host. Created only when service_project_id is set,
# because a personal account often has just one project.
resource "google_compute_shared_vpc_service_project" "service" {
  count           = var.service_project_id == "" ? 0 : 1
  host_project    = google_compute_shared_vpc_host_project.host.project
  service_project = var.service_project_id
}
