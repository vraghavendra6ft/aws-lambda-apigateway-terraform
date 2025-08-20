variable "aws_region" {
  description = "AWS region where resources are created"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "aws-lambda-apigateway-terraform"
}

variable "environment" {
  description = "Name of the environment"
  type        = string
  default     = "dev"
}

variable "lamda_function_name" {
  description = "Name of the lambda function"
  type        = string
  default     = "lambda-as-api"
}

variable "api_gateway_name" {
  description = "Name of api gateway"
  type        = string
  default     = "first-api-gateway"
}

variable "api_gateway_description" {
  description = "Description for the API Gateway"
  type        = string
  default     = "API Gateway for .NET 8 Lambda function"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 512
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "dotnet8"
}

variable "stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "dev"
}

variable "lambda_handler" {
  description = "Lambda function handler"
  type        = string
  default     = "MyLambdaFunction"
}

variable "enable_cors" {
  description = "Enable CORS for API Gateway"
  type        = bool
  default     = true
}

variable "cors_allowed_origins" {
  description = "List of allowed origins for CORS"
  type        = list(string)
  default     = ["*"]
}

variable "cors_allowed_methods" {
  description = "List of allowed methods for CORS"
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
}

variable "cors_allowed_headers" {
  description = "List of allowed headers for CORS"
  type        = list(string)
  default     = ["Content-Type", "X-Amz-Date", "Authorization", "X-Api-Key", "X-Amz-Security-Token"]
}
