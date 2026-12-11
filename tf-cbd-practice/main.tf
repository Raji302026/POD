variable "release" {
  type    = string
  default = "v1"
}

resource "terraform_data" "plain" {
  input            = var.release
  triggers_replace = var.release

  provisioner "local-exec" {
    command = "echo created plain ${self.input} >> order.log"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "echo destroyed plain ${self.input} >> order.log"
  }
}

resource "terraform_data" "cbd" {
  input            = var.release
  triggers_replace = var.release

  lifecycle {
    create_before_destroy = true
  }

  provisioner "local-exec" {
    command = "echo created cbd ${self.input} >> order.log"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "echo destroyed cbd ${self.input} >> order.log"
  }
}

resource "terraform_data" "named" {
  input            = var.release
  triggers_replace = var.release

  lifecycle {
    create_before_destroy = true
  }

  provisioner "local-exec" {
    command = "if [ -e slot.txt ]; then echo 'create failed named ${self.input}' >> order.log; exit 1; fi; echo ${self.input} > slot.txt; echo created named ${self.input} >> order.log"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "rm -f slot.txt; echo destroyed named ${self.input} >> order.log"
  }
}
