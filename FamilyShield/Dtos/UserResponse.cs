namespace FamilyShield.Dtos;

// O que a API devolve sobre o usuário (a entidade User nunca sai da API).
public record UserResponse(
    Guid Id,
    string FullName,
    string Phone,
    string? Email,
    string Keyword,
    DateTime CreatedAt);
