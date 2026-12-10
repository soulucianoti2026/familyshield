variable "aws_region" {
  description = "Região AWS onde os recursos serão provisionados"
  type        = string
  default     = "us-east-1"
}

variable "owner" {
  description = "Sufixo padrão <serviçoAWS>-<owner>"
  type        = string
  default     = "marcelo"
}

variable "supabase_url" {
  description = "URL do projeto no Supabase"
  type        = string
  sensitive   = true
  default     = "https://placeholder.supabase.co"
}

variable "supabase_service_role_key" {
  description = "Chave service_role do Supabase"
  type        = string
  sensitive   = true
  default     = "placeholder-key"
}