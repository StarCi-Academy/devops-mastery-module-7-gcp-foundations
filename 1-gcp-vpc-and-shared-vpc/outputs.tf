output "vpc_id" {
  description = "Full ID of the global custom-mode VPC."
  value       = google_compute_network.api_vpc.id
}

output "vpc_self_link" {
  description = "Self link of the global VPC, useful for cross-project references."
  value       = google_compute_network.api_vpc.self_link
}

output "subnet_us_cidr" {
  description = "CIDR of the US regional subnet."
  value       = google_compute_subnetwork.api_us.ip_cidr_range
}

output "subnet_asia_cidr" {
  description = "CIDR of the Asia regional subnet."
  value       = google_compute_subnetwork.api_asia.ip_cidr_range
}

output "shared_vpc_host_project" {
  description = "The project marked as the Shared VPC host."
  value       = google_compute_shared_vpc_host_project.host.project
}
