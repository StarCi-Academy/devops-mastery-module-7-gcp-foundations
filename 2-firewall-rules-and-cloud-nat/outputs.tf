# outputs.tf — values Terraform prints after apply, readable via `terraform output`.

output "network_self_link" {
  description = "Self-link of the lab VPC network."
  value       = google_compute_network.lab.self_link
}

output "subnet_self_link" {
  description = "Self-link of the regional lab subnet."
  value       = google_compute_subnetwork.lab.self_link
}

output "nat_address" {
  description = "Reserved static external IP used by Cloud NAT — the stable egress IP of private instances."
  value       = google_compute_address.nat.address
}

output "router_name" {
  description = "Name of the Cloud Router anchoring the Cloud NAT."
  value       = google_compute_router.lab.name
}

output "nat_name" {
  description = "Name of the Cloud NAT providing private egress."
  value       = google_compute_router_nat.lab.name
}

output "firewall_rules" {
  description = "Names of the three firewall rules created (ingress SSH, egress deny-all, egress allow-HTTPS)."
  value = [
    google_compute_firewall.allow_iap_ssh.name,
    google_compute_firewall.deny_egress_all.name,
    google_compute_firewall.allow_egress_https.name,
  ]
}
