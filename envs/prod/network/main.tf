module "vpc" {
  source = "../../../modules/vpc"

  name                 = "tf-platform-prod"
  cidr_block           = "10.1.0.0/16"
  azs                  = ["eu-west-3a", "eu-west-3b"]
  public_subnet_cidrs  = ["10.1.1.0/24", "10.1.2.0/24"]
  private_subnet_cidrs = ["10.1.11.0/24", "10.1.12.0/24"]
  single_nat_gateway   = false
}
