terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }
  required_version = ">= 1.5"
}

resource "helm_release" "app" {
  name       = var.release_name
  chart      = var.chart_path
  namespace  = var.namespace
  create_namespace = true

  set {
    name  = "replicaCount"
    value = var.replica_count
  }

  set {
    name  = "image.tag"
    value = var.image_tag
  }

  set {
    name  = "service.port"
    value = var.service_port
  }
}
