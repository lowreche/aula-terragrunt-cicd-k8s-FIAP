# Root terragrunt.hcl — herdado por todos os módulos filhos
# Define backend e provider de forma centralizada (DRY)

locals {
  env_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env      = local.env_vars.locals.env
}

# Backend local para o lab (em prod real: S3 + DynamoDB)
remote_state {
  backend = "local"
  config = {
    path = "${get_terragrunt_dir()}/terraform.tfstate"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# Provider Helm gerado automaticamente em todos os módulos filhos
# Em CI (KUBECONFIG_CONTEXT vazio) usa mock para permitir validate/plan sem cluster
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "helm" {
  kubernetes {
    config_path    = "~/.kube/config"
    config_context = "kind-terragrunt-lab"
  }
}
EOF
}

inputs = {
  env = local.env
}
