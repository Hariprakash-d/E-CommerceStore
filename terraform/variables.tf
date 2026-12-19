variable "aws_region" {
  description = "AWS Region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "dockerhub_user" {
  description = "Your Docker Hub username"
  type        = string
  default     = "hariprakashd"
}
