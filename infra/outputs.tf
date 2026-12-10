output "secret_name" {
  description = "Nome do segredo criado no AWS Secrets Manager"
  value       = aws_secretsmanager_secret.app_secrets.name
}

output "secret_arn" {
  description = "ARN do segredo no AWS Secrets Manager"
  value       = aws_secretsmanager_secret.app_secrets.arn
}

output "iam_role_arn" {
  description = "ARN da Execution Role da Lambda"
  value       = aws_iam_role.lambda_exec.arn
}

output "lambda_function_name" {
  description = "Nome da função AWS Lambda"
  value       = aws_lambda_function.api.function_name
}

output "lambda_function_arn" {
  description = "ARN da função AWS Lambda"
  value       = aws_lambda_function.api.arn
}

output "api_base_url" {
  description = "URL base HTTPS do API Gateway (para usar no app Flutter)"
  value       = aws_apigatewayv2_api.http_api.api_endpoint
}

output "api_health_url" {
  description = "Endpoint de health check"
  value       = "${aws_apigatewayv2_api.http_api.api_endpoint}/v1/health"
}

output "api_analyze_url" {
  description = "Endpoint de análise de mensagens"
  value       = "${aws_apigatewayv2_api.http_api.api_endpoint}/v1/analyze"
}