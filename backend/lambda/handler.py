import json
import logging
import os
import re

logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Cache em memória (fica fora do lambda_handler para ser reaproveitado entre chamadas)
_SECRETS_CACHE = None


def get_secrets() -> dict:
    """Lê o segredo JSON do AWS Secrets Manager (secretsmanager-marcelo) com cache."""
    global _SECRETS_CACHE
    if _SECRETS_CACHE is not None:
        return _SECRETS_CACHE

    secret_name = os.environ.get("SECRET_NAME", "secretsmanager-marcelo")

    # Permite testar localmente sem precisar chamar a AWS
    if os.environ.get("LOCAL_TEST") == "true":
        _SECRETS_CACHE = {"SUPABASE_URL": "local-mock"}
        return _SECRETS_CACHE

    import boto3

    client = boto3.client("secretsmanager")
    response = client.get_secret_value(SecretId=secret_name)
    _SECRETS_CACHE = json.loads(response.get("SecretString", "{}"))
    return _SECRETS_CACHE


def analyze_message(text: str) -> dict:
    """Motor inicial de heurística baseado nos 3 cenários do Family Shield."""
    lower = text.lower()
    signals = []

    if re.search(r"(n[uú]mero novo|troquei de (celular|aparelho|n[uú]mero)|celular quebrou)", lower):
        signals.append("Relato de troca repentina de número ou aparelho")

    if re.search(r"(pix|boleto|transfer[eê]ncia|pagar|dinheiro|deposita)", lower):
        signals.append("Pedido direto de pagamento ou transferência financeira")

    if re.search(r"(urgente|agora|r[aá]pido|imediato|hoje ainda)", lower):
        signals.append("Gatilho emocional de urgência para acelerar sua decisão")

    if re.search(r"(pend[eê]ncia|cadastro|clique|link|regularizar)", lower):
        signals.append("Menção genérica a pendência ou pedido de contato sem contexto")

    if len(signals) >= 2 and any("financeira" in s for s in signals):
        risk_level = "HIGH"
        summary = "Alto risco de golpe de falsa identidade."
        next_steps = [
            "Não faça nenhum PIX ou pagamento agora.",
            "Ligue para o número antigo da pessoa salvo na sua agenda.",
            "Confirme a história com outro familiar em comum.",
        ]
    elif len(signals) == 1:
        risk_level = "AMBIGUOUS"
        summary = "Sinais inconclusivos. Faltam informações para confirmar segurança."
        next_steps = [
            "Não clique em links nem responda dados pessoais.",
            "Procure o canal oficial da empresa ou ligue por um número confiável.",
        ]
    else:
        risk_level = "LOW"
        summary = "Nenhum gatilho clássico de golpe detectado, mas valide sempre em canais oficiais."
        next_steps = [
            "Confira diretamente no aplicativo oficial antes de tomar qualquer ação.",
        ]

    return {
        "risk_level": risk_level,
        "summary": summary,
        "signals": signals,
        "verification_plan": next_steps,
    }


def _response(status_code: int, body: dict) -> dict:
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
        },
        "body": json.dumps(body, ensure_ascii=False),
    }


def lambda_handler(event: dict, context=None) -> dict:
    """Ponto de entrada padrão do AWS Lambda integrado ao API Gateway HTTP API (v2)."""
    http_info = event.get("requestContext", {}).get("http", {})
    method = http_info.get("method", "GET").upper()
    path = event.get("rawPath", "/v1/health")

    # Log estruturado SEM registrar o conteúdo da mensagem do usuário (LGPD)
    logger.info(json.dumps({"event": "request_received", "method": method, "path": path}))

    if method == "GET" and path.endswith("/health"):
        secret_loaded = False
        try:
            secrets = get_secrets()
            secret_loaded = bool(secrets)
        except Exception as exc:
            logger.warning(json.dumps({"event": "secret_read_warning", "error": type(exc).__name__}))

        return _response(200, {
            "status": "ok",
            "service": "family-shield-api",
            "secret_configured": secret_loaded,
        })

    if method == "POST" and path.endswith("/analyze"):
        raw_body = event.get("body") or "{}"
        try:
            payload = json.loads(raw_body) if isinstance(raw_body, str) else raw_body
        except json.JSONDecodeError:
            return _response(400, {"error": "JSON inválido no corpo da requisição."})

        message = (payload.get("message") or "").strip()
        if not message:
            return _response(400, {"error": "O campo 'message' é obrigatório."})

        result = analyze_message(message)
        logger.info(json.dumps({"event": "analysis_completed", "risk_level": result["risk_level"]}))
        return _response(200, result)

    return _response(404, {"error": f"Rota não encontrada: {method} {path}"})