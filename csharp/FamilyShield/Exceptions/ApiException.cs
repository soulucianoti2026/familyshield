namespace FamilyShield.Exceptions;

// Erro de regra de negócio com o status HTTP que deve voltar ao app (ex.: 409, 400).
public class ApiException(int statusCode, string message) : Exception(message)
{
    public int StatusCode { get; } = statusCode;
}
