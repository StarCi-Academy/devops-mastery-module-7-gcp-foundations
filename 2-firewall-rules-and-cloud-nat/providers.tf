# providers.tf — terraform{} block + Google provider for the Firewall Rules / Cloud NAT lab.
# This lesson builds firewall rules and private egress from raw resources (no module):
#   google_compute_network + google_compute_subnetwork ->
#   google_compute_firewall (allow-iap-ssh, deny-egress-all, allow-egress-https) ->
#   google_compute_address (static external) ->
#   google_compute_router -> google_compute_router_nat.
# Apply needs GCP credentials; `terraform fmt/validate` run fully offline.

terraform {
  # Floor on a modern CLI: the google_compute_router_nat fields used here
  # (source_subnetwork_ip_ranges_to_nat, log_config, min_ports_per_vm) assume a
  # recent provider, which in turn assumes a recent CLI.
  required_version = ">= 1.5"

  required_providers {
    google = {
      source = "hashicorp/google"
      # `~> 5.10` is the PESSIMISTIC operator: allows >= 5.10.0 and < 6.0.0,
      # i.e. patch + minor upgrades but never the next major (6.x) which may
      # contain breaking changes. Production default.
      version = "~> 5.10"
    }
  }
}

# The Google provider plugin talks to the GCP APIs. `project` and `region` are
# the only arguments we pin here; credentials are taken from the environment
# (GOOGLE_APPLICATION_CREDENTIALS pointing at a service-account key, or an
# Application Default Credentials login) — never hardcoded in HCL.
provider "google" {
  project = var.project_id
  region  = var.region
}
