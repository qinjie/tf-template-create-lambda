variable "project" {
  description = "Project name"
  type        = string
  default     = "test"
}

variable "environment" {
  description = "Environment"
  type        = string
  default     = "dev"
}

variable "python_version" {
  type        = string
  default     = "python3.11"
  description = "Python version"
}

variable "tags" {
  description = "Tags to set on the lambda function."
  type        = map(string)
  default     = {}
}

variable "lambda_layers" {
  description = "Layers for the lambda function"
  type        = list(string)
  default     = []
}
