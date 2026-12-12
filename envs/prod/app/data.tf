# Network outputs (vpc_id, subnet IDs) from the prod network layer
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket  = var.state_bucket
    key     = "envs/prod/network/terraform.tfstate"
    region  = "eu-west-3"
    profile = "default"
  }
}

data "aws_vpc" "this" {
  id = data.terraform_remote_state.network.outputs.vpc_id
}

locals {
  name               = "tf-platform-prod-app"
  vpc_id             = data.terraform_remote_state.network.outputs.vpc_id
  vpc_cidr           = data.aws_vpc.this.cidr_block
  public_subnet_ids  = data.terraform_remote_state.network.outputs.public_subnet_ids
  private_subnet_ids = data.terraform_remote_state.network.outputs.private_subnet_ids
  container_port     = 3000
}
