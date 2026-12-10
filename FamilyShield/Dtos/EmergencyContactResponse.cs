namespace FamilyShield.Dtos;

public record EmergencyContactResponse(Guid Id, string Name, string Phone, string? Relationship, DateTime CreatedAt);
