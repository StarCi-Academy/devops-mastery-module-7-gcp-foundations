# variables.tf — typed inputs with validation (fail fast at plan time).

variable "project_id" {
  description = "GCP project ID that owns the VPC, firewall rules, router and NAT."
  type        = string
}

variable "region" {
  description = "GCP region for the subnet, Cloud Router, Cloud NAT and the static address."
  type        = string
  default     = "asia-southeast1"
}

variable "subnet_cidr" {
  description = "Primary CIDR for the lab subnet (RFC1918 private space)."
  type        = string
  default     = "10.30.0.0/20"

  validation {
    # Accept any valid IPv4 CIDR; reject typos before any GCP call.
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "subnet_cidr must be a valid IPv4 CIDR, e.g. 10.30.0.0/20."
  }
}

variable "lesson" {
  description = "Lesson slug, propagated as a network label for cleanup and cost tracking."
  type        = string
  default     = "firewall-rules-and-cloud-nat"
}
