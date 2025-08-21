variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "dotnet8"
}

variable "handler" {
  description = "Lambda function handler"
  type        = string
  default     = "MyLambdaFunction"
}

variable "timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 512
}

variable "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "source_path" {
  description = "Path to the Lambda function source code"
  type        = string
  default     = "./lambda/src"
}

variable "publish_path" {
  description = "Path where the Lambda function will be published"
  type        = string
  default     = "./lambda/publish"
}
