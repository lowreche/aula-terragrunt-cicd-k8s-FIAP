include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/helm-release"
}

inputs = {
  release_name  = "demo-app"
  chart_path    = "${get_repo_root()}/lab/app/chart"
  namespace     = "app-dev"
  replica_count = 1
  image_tag     = "latest"
  service_port  = 80
}
