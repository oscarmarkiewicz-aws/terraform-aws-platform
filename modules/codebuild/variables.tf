variable "name" {
  description = "Project name, also the prefix for the bucket, role and log group"
  type        = string
}

variable "ecr_repository_url" {
  description = "ECR repository the build pushes to"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ECR repository ARN, the only repository the build role can push to"
  type        = string
}

variable "source_key" {
  description = "Object key of the zipped source in the source bucket"
  type        = string
  default     = "app.zip"
}

variable "image" {
  description = "CodeBuild curated image"
  type        = string
  default     = "aws/codebuild/amazonlinux-x86_64-standard:6.0"
}

variable "compute_type" {
  description = "CodeBuild compute type"
  type        = string
  default     = "BUILD_GENERAL1_SMALL"
}

variable "build_timeout" {
  description = "Build timeout in minutes"
  type        = number
  default     = 15
}

variable "log_retention_days" {
  description = "Retention of the build logs"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}
