resource "aws_apigatewayv2_api" "main" {
  name          = var.api_name
  protocol_type = "HTTP"
  description   = var.api_description

  cors_configuration {
    allow_credentials = false
    allow_headers     = var.enable_cors ? var.cors_allowed_headers : []
    allow_methods     = var.enable_cors ? var.cors_allowed_methods : []
    allow_origins     = var.enable_cors ? var.cors_allowed_origins : []
    expose_headers    = []
    max_age           = 0
  }

  tags = {
    Name        = var.api_name
    Project     = var.project_name
    Environment = var.environment
  }
}

# API GATEWAY --> LAMBDA INTEGRATION

resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.main.id
  integration_type = "AWS_PROXY"
  integration_uri  = "${var.lambda_invoke_arn}/invocations"


  integration_method     = "POST"
  payload_format_version = "2.0"
  timeout_milliseconds   = 30000

  request_parameters = {}

  depends_on = [aws_apigatewayv2_api.main]
}

# ROUTING

# DEFAULT CATCH-ALL-ROUTE 
resource "aws_apigatewayv2_route" "default_route" {
  api_id     = aws_apigatewayv2_api.main.id
  route_key  = "$default"
  target     = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  depends_on = [aws_apigatewayv2_integration.lambda_integration]
}

# GET /
resource "aws_apigatewayv2_route" "get_route" {
  api_id     = aws_apigatewayv2_api.main.id
  route_key  = "GET /"
  target     = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  depends_on = [aws_apigatewayv2_integration.lambda_integration]
}

# POST /
resource "aws_apigatewayv2_route" "post_route" {
  api_id     = aws_apigatewayv2_api.main.id
  route_key  = "POST /"
  target     = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  depends_on = [aws_apigatewayv2_integration.lambda_integration]
}

# ANY /api/{proxy+}
resource "aws_apigatewayv2_route" "api_route" {
  api_id     = aws_apigatewayv2_api.main.id
  route_key  = "ANY /api/{proxy+}"
  target     = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
  depends_on = [aws_apigatewayv2_integration.lambda_integration]
}

# Deployment stage
resource "aws_apigatewayv2_stage" "main" {
  api_id      = aws_apigatewayv2_api.main.id
  name        = var.stage_name
  auto_deploy = true

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_logs.arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
    })
  }

  tags = {
    Name        = "${var.api_name}-${var.stage_name}"
    Project     = var.project_name
    Environment = var.environment
  }

  depends_on = [aws_cloudwatch_log_group.api_gateway_logs]
}

# CloudWatch log group for API Gateway logs
resource "aws_cloudwatch_log_group" "api_gateway_logs" {
  name              = "/aws/api_gw/${var.api_name}"
  retention_in_days = 7

  tags = {
    Name        = "${var.api_name}-logs"
    Project     = var.project_name
    Environment = var.environment
  }
}
