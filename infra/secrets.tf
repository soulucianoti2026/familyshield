resource "aws_secretsmanager_secret" "app_secrets" {
  name                    = "secretsmanager-${var.owner}"
  description             = "Credenciais do backend Family Shield (Supabase e integrações)"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "app_secrets_version" {
  secret_id = aws_secretsmanager_secret.app_secrets.id
  secret_string = jsonencode({
    SUPABASE_URL              = var.supabase_url
    SUPABASE_SERVICE_ROLE_KEY = var.supabase_service_role_key
  })
}