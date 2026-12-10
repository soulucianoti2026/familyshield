import json
import os
import unittest

os.environ["LOCAL_TEST"] = "true"

import handler


class TestFamilyShieldLambda(unittest.TestCase):
    def test_health_endpoint(self):
        event = {
            "rawPath": "/v1/health",
            "requestContext": {"http": {"method": "GET"}},
        }
        resp = handler.lambda_handler(event)
        body = json.loads(resp["body"])
        self.assertEqual(resp["statusCode"], 200)
        self.assertEqual(body["status"], "ok")
        self.assertTrue(body["secret_configured"])

    def test_analyze_high_risk(self):
        event = {
            "rawPath": "/v1/analyze",
            "requestContext": {"http": {"method": "POST"}},
            "body": json.dumps({
                "message": "Oi pai, troquei de número. Preciso pagar um boleto urgente, faz um PIX agora!"
            }),
        }
        resp = handler.lambda_handler(event)
        body = json.loads(resp["body"])
        self.assertEqual(resp["statusCode"], 200)
        self.assertEqual(body["risk_level"], "HIGH")
        self.assertGreaterEqual(len(body["signals"]), 2)

    def test_analyze_ambiguous(self):
        event = {
            "rawPath": "/v1/analyze",
            "requestContext": {"http": {"method": "POST"}},
            "body": json.dumps({
                "message": "Olá, existe uma pendência no seu cadastro."
            }),
        }
        resp = handler.lambda_handler(event)
        body = json.loads(resp["body"])
        self.assertEqual(resp["statusCode"], 200)
        self.assertEqual(body["risk_level"], "AMBIGUOUS")

    def test_analyze_low_risk(self):
        event = {
            "rawPath": "/v1/analyze",
            "requestContext": {"http": {"method": "POST"}},
            "body": json.dumps({
                "message": "Lembrete: reunião da escola amanhã às 19h."
            }),
        }
        resp = handler.lambda_handler(event)
        body = json.loads(resp["body"])
        self.assertEqual(resp["statusCode"], 200)
        self.assertEqual(body["risk_level"], "LOW")


if __name__ == "__main__":
    unittest.main()