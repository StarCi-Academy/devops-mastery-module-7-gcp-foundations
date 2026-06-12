# main.tf — VPC + subnet, three firewall rules (priority/direction/target),
# a static external address, a Cloud Router and a Cloud NAT for private egress.

locals {
  # IAP TCP forwarding fixed source range. Only Google's IAP proxy uses IPs in
  # this block, so allowing it for SSH never exposes port 22 to the public net.
  iap_range = "35.235.240.0/20"
}

# ---------------------------------------------------------------------------
# Network: a custom-mode VPC with a single regional subnet. Instances in this
# subnet have NO external IP (private egress is provided by Cloud NAT below).
# ---------------------------------------------------------------------------
resource "google_compute_network" "lab" {
  name                    = "fw-nat-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "lab" {
  name                     = "fw-nat-subnet"
  network                  = google_compute_network.lab.id
  region                   = var.region
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# ---------------------------------------------------------------------------
# Firewall rule 1 — allow SSH (tcp:22) from the IAP range only, priority 1000.
# direction defaults to INGRESS. target_tags scopes the rule to instances that
# carry the "iap-ssh" tag.
# ---------------------------------------------------------------------------
resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "allow-iap-ssh"
  network   = google_compute_network.lab.id
  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [local.iap_range]
  target_tags   = ["iap-ssh"]
}

# ---------------------------------------------------------------------------
# Firewall rule 2 — deny ALL egress at priority 1000 for tagged instances.
# By itself this would cut every outbound connection. Rule 3 (priority 900,
# higher precedence because the value is LOWER) punches a narrow hole for HTTPS.
# This pair demonstrates priority-based, first-match-wins evaluation.
# ---------------------------------------------------------------------------
resource "google_compute_firewall" "deny_egress_all" {
  name      = "deny-egress-all"
  network   = google_compute_network.lab.id
  direction = "EGRESS"
  priority  = 1000

  deny {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["locked-egress"]
}

resource "google_compute_firewall" "allow_egress_https" {
  name      = "allow-egress-https"
  network   = google_compute_network.lab.id
  direction = "EGRESS"
  priority  = 900

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = ["locked-egress"]
}

# ---------------------------------------------------------------------------
# Static external address — a reserved regional EXTERNAL IP in PREMIUM tier.
# Cloud NAT consumes it via nat_ips with MANUAL_ONLY allocation so the egress
# IP is stable (allow-listable by partners), instead of an ephemeral AUTO IP.
# ---------------------------------------------------------------------------
resource "google_compute_address" "nat" {
  name         = "fw-nat-ip"
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
  region       = var.region
  labels       = { lesson = var.lesson }
}

# ---------------------------------------------------------------------------
# Cloud Router — the control-plane object a Cloud NAT must attach to. No VPN or
# Interconnect here, so the bgp block is omitted; the router only anchors NAT.
# ---------------------------------------------------------------------------
resource "google_compute_router" "lab" {
  name    = "fw-nat-router"
  network = google_compute_network.lab.id
  region  = var.region
}

# ---------------------------------------------------------------------------
# Cloud NAT — distributed, software-defined SNAT. No NAT instance or gateway VM
# exists; GCP runs it inside the SDN fabric. It gives instances WITHOUT an
# external IP outbound internet access while staying unreachable from inbound.
# ---------------------------------------------------------------------------
resource "google_compute_router_nat" "lab" {
  name   = "fw-nat-gw"
  router = google_compute_router.lab.name
  region = var.region

  nat_ip_allocate_option = "MANUAL_ONLY"
  nat_ips                = [google_compute_address.nat.self_link]

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.lab.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  min_ports_per_vm = 64

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
