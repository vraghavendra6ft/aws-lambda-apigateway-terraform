# Local tags for best practices
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

#IAM Module

module "iam" {
  source               = "./iam"
  lambda_function_name = var.lamda_function_name
  project_name         = var.project_name
  environment          = var.environment
}

#Lambda module
module "lambda" {
  source          = "./lambda"
  function_name   = var.lamda_function_name
  runtime         = var.lambda_runtime
  handler         = var.lambda_handler
  timeout         = var.lambda_timeout
  memory_size     = var.lambda_memory_size
  lambda_role_arn = module.iam.lambda_role_arn
  project_name    = var.project_name
  environment     = var.environment
}

#APIGATEWAY module

module "api_gateway" {
  source               = "./api-gateway"
  api_name             = var.api_gateway_name
  api_description      = var.api_gateway_description
  stage_name           = var.stage_name
  lambda_function_name = module.lambda.function_name
  lambda_invoke_arn    = module.lambda.invoke_arn
  enable_cors          = var.enable_cors
  cors_allowed_headers = var.cors_allowed_headers
  cors_allowed_methods = var.cors_allowed_methods
  cors_allowed_origins = var.cors_allowed_origins
  project_name         = var.project_name
  environment          = var.environment
}

resource "aws_lambda_permission" "api_gateway_invoke" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:invokeFucntion"
  function_name = module.lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${module.api_gateway.api_execution_arn}/*/*"
  depends_on    = [module.lambda, module.api_gateway]

}

