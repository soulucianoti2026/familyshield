resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/lambda-${var.owner}"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "apigw_logs" {
  name              = "cloudwatch-${var.owner}"
  retention_in_days = 7
}