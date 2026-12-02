include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../../modules/helm-release"
}

# ============================================================
# 🎯 LIVE CODING 
# ============================================================
#   replica_count = 2   (dev tem 1)
#   image_tag     = "stable"  (dev tem "latest")
#   namespace     = "app-prod"
# ============================================================

inputs = {
  release_name  = "demo-app"
  chart_path    = "${get_repo_root()}/lab/app/chart"
  namespace     = "app-prod"
  service_port  = 80

  # 🎯 PASSO 1: descomente a linha abaixo e rode: terragrunt plan
  # replica_count = 3

  # 🎯 PASSO 2: descomente a linha abaixo e rode: terragrunt plan novamente
  # image_tag = "stable"
}
