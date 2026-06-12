# Read the existing project — the resource + billing + IAM isolation unit.
# We read (not create) because a foundation lab uses a pre-existing sandbox project.
data "google_project" "current" {
  project_id = var.project_id
}

# A robot identity for the workload (Terraform / CI / app). Creating it grants NO
# permission — a fresh SA is a zero-permission identity. Permission comes from the
# bindings below.
resource "google_service_account" "deployer" {
  account_id   = "deployer-${var.student}"
  display_name = "Deployer SA for lesson 0"
  description  = "Least-privilege service account used by Terraform to deploy lesson resources"
  project      = var.project_id
  disabled     = false
}

# A least-privilege custom role: only the read verbs the workload needs.
resource "google_project_iam_custom_role" "deployer" {
  role_id     = "lessonDeployer${title(var.student)}"
  title       = "Lesson Deployer (least privilege)"
  description = "Minimal permissions to list and read compute + storage for the lesson"
  project     = var.project_id
  stage       = "GA"
  permissions = [
    "compute.instances.list",
    "compute.instances.get",
    "storage.buckets.list",
    "storage.objects.list",
  ]
}

# Non-authoritative binding: adds the SA to the custom role without touching other
# members of that role.
resource "google_project_iam_member" "deployer_custom" {
  project = var.project_id
  role    = google_project_iam_custom_role.deployer.id
  member  = google_service_account.deployer.member
}

# Non-authoritative binding: a human gets read-only on the whole project.
resource "google_project_iam_member" "human_viewer" {
  project = var.project_id
  role    = "roles/viewer"
  member  = "user:${var.viewer_email}"
}
