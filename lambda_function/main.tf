data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy_document" "sqs" {
  statement {
    effect = "Allow"
    actions = [
      "sqs:*",
      "logs:*",
      "xray:*"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "iam_for_lambda" {
  name               = "iam_lambda_${var.project}"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

locals {
  lambda_func_zip = "${path.module}/lambda_function.zip"
}

data "archive_file" "lambda_func" {
  type        = "zip"
  source_dir  = "src"
  output_path = local.lambda_func_zip
}

resource "aws_lambda_function" "lambda_func" {
  filename         = local.lambda_func_zip
  function_name    = "lambda_${var.project}_${var.environment}"
  handler          = "main.lambda_handler"
  layers           = var.lambda_layers
  role             = aws_iam_role.iam_for_lambda.arn
  runtime          = var.python_version
  source_code_hash = data.archive_file.lambda_func.output_base64sha256

  environment {
    variables = {
      foo = "bar"
    }
  }
  tracing_config {
    mode = "Active"
  }

  tags = var.tags
}
