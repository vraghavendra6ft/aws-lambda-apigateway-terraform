# specify the terraform version and aws provider details
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
        source = "hashicorp/aws",
        version = "~> 5.0"
    }
    archive = {
        source = "hashicorp/archive",
        version = "~> 2.2"
    }
  }
}

provider "aws" {
    region = var.aws_region

    default_tags {
        tags = {
            project = var.project_name
            Environment = var.environment,
            ManagedBy = "terraform"
        }
    }
}