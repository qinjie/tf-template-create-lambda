terraform {
  backend "s3" {}

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.11.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "lambda_layer" {
  source         = "./lambda_layer"
  project        = var.project
  python_version = var.python_version
}

module "lambda_function" {
  source         = "./lambda_function"
  project        = var.project
  python_version = var.python_version
  lambda_layers  = [module.lambda_layer.arn]
  tags           = var.tags
}
