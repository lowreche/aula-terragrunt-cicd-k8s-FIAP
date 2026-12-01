variable "release_name" {
  type    = string
  default = "demo-app"
}

variable "chart_path" {
  type = string
}

variable "namespace" {
  type = string
}

variable "replica_count" {
  type    = number
  default = 1
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "service_port" {
  type    = number
  default = 80
}

variable "env" {
  type = string
}
