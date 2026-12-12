variable "name" {
  description = "DB instance identifier and prefix for related resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the DB subnet group"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "ECS task security group, the only allowed source"
  type        = string
}

variable "engine_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "18.3"
}

variable "instance_class" {
  description = "DB instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Storage in GiB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Name of the database created on the instance"
  type        = string
  default     = "app"
}

variable "username" {
  description = "Master username"
  type        = string
  default     = "app_admin"
}

variable "multi_az" {
  description = "true = standby instance in a second AZ"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days of automated backups"
  type        = number
  default     = 1
}

variable "deletion_protection" {
  description = "Blocks deletion of the instance"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "true = no snapshot when the instance is deleted"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}
