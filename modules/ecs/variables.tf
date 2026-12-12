variable "name" {
  description = "Name of the cluster, service, task family and prefix for related resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR, destination for database traffic"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the tasks"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "ALB security group, the only allowed source of app traffic"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group for the tasks"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ECR repository the execution role can pull from"
  type        = string
}

variable "image" {
  description = "Container image, repository URL with tag"
  type        = string
}

variable "container_name" {
  description = "Container name in the task definition"
  type        = string
  default     = "app"
}

variable "container_port" {
  description = "Port the app listens on"
  type        = number
  default     = 3000
}

variable "cpu" {
  description = "Task CPU units (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "Task memory in MiB"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of running tasks"
  type        = number
  default     = 1
}

variable "db_host" {
  description = "Database host"
  type        = string
}

variable "db_port" {
  description = "Database port"
  type        = number
  default     = 5432
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager secret with the database username and password"
  type        = string
}

variable "log_retention_days" {
  description = "Retention of the container logs"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}
