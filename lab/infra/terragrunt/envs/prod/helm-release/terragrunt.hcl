include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/helm-release"
}

inputs = {
  release_name  = "demo-app"
  chart_path    = "${get_repo_root()}/lab/app/chart"
  namespace     = "app-prod"
  replica_count = 2
  image_tag     = "stable"
  service_port  = 80
}
