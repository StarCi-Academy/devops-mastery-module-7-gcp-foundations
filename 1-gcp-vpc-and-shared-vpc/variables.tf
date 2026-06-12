variable "project_id" {
  description = "The GCP project ID that owns the global VPC (the Shared VPC host project)."
  type        = string
}

variable "region" {
  description = "Default region for the provider. The VPC is global; subnets are regional."
  type        = string
  default     = "us-central1"
}

variable "student" {
  description = "Student tag used to make the VPC and subnet names unique per learner."
  type        = string
}

variable "region_us" {
  description = "First region for a subnet of the global VPC (cheapest US region)."
  type        = string
  default     = "us-central1"
}

variable "region_asia" {
  description = "Second region for a subnet of the same global VPC (serves Vietnam)."
  type        = string
  default     = "asia-southeast1"
}

variable "cidr_us" {
  description = "CIDR range for the us subnet. Must not overlap cidr_asia."
  type        = string
  default     = "10.0.0.0/20"
}

variable "cidr_asia" {
  description = "CIDR range for the asia subnet. Must not overlap cidr_us."
  type        = string
  default     = "10.1.0.0/20"
}

variable "service_project_id" {
  description = "A second project attached to the host as a Shared VPC service project."
  type        = string
  default     = ""
}
