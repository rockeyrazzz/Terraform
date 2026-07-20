variable "secret_name" {
  description = "Name of the secret"
  type        = string
}

variable "recovery_window_in_days" {
  description = "Days before permanent deletion"
  type        = number
  default     = 7
}

variable "environment" {
  description = "Environment"
  type        = string
}

variable "tags" {
  description = "Tags for the secret"
  type        = map(string)
  default     = {}
}