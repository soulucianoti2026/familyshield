data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/../backend/lambda/handler.py"
  output_path = "${path.module}/lambda-${var.owner}.zip"
}

resource "aws_lambda_function" "api" {
  function_name    = "lambda-${var.owner}"
  role             = aws_iam_role.lambda_exec.arn
  runtime          = "python3.12"
  handler          = "handler.lambda_handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 15
  memory_size      = 256

  environment {
    variables = {
      SECRET_NAME = aws_secretsmanager_secret.app_secrets.name
      APP_ENV     = "dev"
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_logs,
    aws_iam_role_policy.lambda_secrets_read,
  ]
}