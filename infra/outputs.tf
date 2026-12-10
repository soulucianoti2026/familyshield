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