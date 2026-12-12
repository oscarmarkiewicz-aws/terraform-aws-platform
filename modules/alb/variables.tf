variable "name" {
  description = "Name of the ALB, target group and security group (max 32 characters)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR, the only destination the ALB can send traffic to"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the ALB, one per AZ"
  type        = list(string)
}

variable "target_port" {
  description = "Port the app listens on"
  type        = number
}

variable "health_check_path" {
  description = "Health check path of the target group"
  type        = string
  default     = "/health"
}

variable "deregistration_delay" {
  description = "Seconds the ALB waits for open requests before a target is removed"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}
