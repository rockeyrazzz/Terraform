variable "repositories" {
  description = "List of ECR repositories to create"
  type        = list(string)
  default     = []
}

variable "environment" {
  description = "Environment"
  type        = string
}

variable "tags" {
  description = "Tags for ECR resources"
  type        = map(string)
  default     = {}
}