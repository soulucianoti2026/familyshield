using FamilyShield.Models;

namespace FamilyShield.Dtos;

public record AlertResponse(Guid Id, Guid AnalysisId, RiskLevel RiskLevel, string Title, string Summary, DateTime CreatedAt);
