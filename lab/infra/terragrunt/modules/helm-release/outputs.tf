output "release_name" {
  value = helm_release.app.name
}

output "namespace" {
  value = helm_release.app.namespace
}

output "status" {
  value = helm_release.app.status
}
