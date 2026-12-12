variable "state_bucket" {
  description = "State bucket name, passed with -var so no account ID is stored in the repo"
  type        = string
}

variable "image_tag" {
  description = "Image tag deployed by the ECS service"
  type        = string
  default     = "latest"
}
