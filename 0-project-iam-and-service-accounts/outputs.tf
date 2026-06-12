output "project_number" {
  description = "The numeric project number of the isolation unit."
  value       = data.google_project.current.number
}

output "deployer_sa_email" {
  description = "Email of the created deployer service account."
  value       = google_service_account.deployer.email
}

output "deployer_sa_member" {
  description = "The service account member string (serviceAccount:<email>) for use in bindings."
  value       = google_service_account.deployer.member
}

output "custom_role_id" {
  description = "Full ID of the least-privilege custom role."
  value       = google_project_iam_custom_role.deployer.id
}
