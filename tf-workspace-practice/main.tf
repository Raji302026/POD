locals {
  replicas = terraform.workspace == "prod" ? 3 : 1
}

resource "terraform_data" "app" {
  count = local.replicas
  input = "${terraform.workspace}-${count.index}"
}

output "workspace" {
  value = terraform.workspace
}
