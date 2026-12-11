variable "name" {
  description = "Prefix for resource names"
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR block"
  type        = string
}

variable "azs" {
  description = "Availability Zones, one public and one private subnet per AZ"
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets, same order as azs"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets, same order as azs"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "true = one NAT Gateway shared by all AZs, false = one NAT Gateway per AZ"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}