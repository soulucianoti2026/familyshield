namespace FamilyShield.Dtos;

public record UserResponse(Guid Id, string FullName, string Phone, string? Email, string Keyword, DateTime CreatedAt);
