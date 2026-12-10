terraform {
  backend "local" {
    path = "state/lab.tfstate"
  }
}

resource "terraform_data" "slow" {
  provisioner "local-exec" {
    command = "sleep 30"
  }
}
