output "arn" {
  description = "ARN of the lambda layer"
  value       = aws_lambda_layer_version.lambda_layer.arn
}
