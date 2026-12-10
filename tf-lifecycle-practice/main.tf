variable "msg" {
  type    = string
  default = "v1"
}

resource "terraform_data" "guarded" {
  input = var.msg

  lifecycle {
    prevent_destroy = true
  }
}

resource "terraform_data" "ignored" {
  input = var.msg

  lifecycle {
    ignore_changes = [input]
  }
}

resource "terraform_data" "plain" {
  input = var.msg
}
