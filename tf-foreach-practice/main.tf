variable "names" {
  type    = list(string)
  default = ["app", "db", "cache"]
}

variable "env" {
  type    = string
  default = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.env)
    error_message = "env must be dev, test or prod."
  }
}

resource "terraform_data" "by_count" {
  count            = length(var.names)
  triggers_replace = var.names[count.index]
}

resource "terraform_data" "by_key" {
  for_each         = toset(var.names)
  triggers_replace = each.key
}

output "env" {
  value = var.env
}
