# Package the Lambda function source into a zip file
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = var.source_path
  output_path = "${var.publish_path}/${var.function_name}.zip"
  excludes    = ["bin", "obj"]

  depends_on = [null_resource.dotnet_build]
}

# Build the .NET project by running 'dotnet publish'
resource "null_resource" "dotnet_build" {
  provisioner "local-exec" {
    command = "cd ${var.source_path} && dotnet publish -c Release -r win-x64 -o ../publish --self-contained false"
  }

  triggers = {
    always_run = timestamp()
  }
}

# Define the Lambda function resource
resource "aws_lambda_function" "main" {
  filename      = data.archive_file.lambda_zip.output_path
  function_name = var.function_name
  role          = var.lambda_role_arn
  handler       = var.handler
  runtime       = var.runtime
  timeout       = var.timeout
  memory_size   = var.memory_size

  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      ENVIRONMENT = var.environment
      PROJECT     = var.project_name
    }
  }

  tags = {
    Name        = var.function_name
    Project     = var.project_name
    Environment = var.environment
  }

  depends_on = [
    data.archive_file.lambda_zip,
    aws_cloudwatch_log_group.lambda_logs
  ]
}

# Create a CloudWatch log group for Lambda logs
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = 7

  tags = {
    Name        = "${var.function_name}-logs"
    Project     = var.project_name
    Environment = var.environment
  }
}
