variable "name" {
  description = "Repository name"
  type        = string
}

variable "force_delete" {
  description = "true = destroy deletes the repository even if it contains images"
  type        = bool
  default     = false
}

variable "max_image_count" {
  description = "Number of images kept by the lifecycle policy"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Extra tags for all resources in the module"
  type        = map(string)
  default     = {}
}
