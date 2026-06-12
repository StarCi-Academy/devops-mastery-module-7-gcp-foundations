variable "project_id" {
  description = "The GCP project ID (the isolation unit) where IAM resources are created."
  type        = string
}

variable "region" {
  description = "Default region for the provider. IAM is global; this only sets the provider default."
  type        = string
  default     = "us-central1"
}

variable "student" {
  description = "Student tag used to make the service account and custom role names unique."
  type        = string
}

variable "viewer_email" {
  description = "A Google account email granted roles/viewer (read-only) on the project."
  type        = string
}
