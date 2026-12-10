namespace FamilyShield.Dtos;

public record HomeResponse(
    string? UserName,
    bool ProtectionActive,
    int AnalysesToday,
    int AttentionRequests,
    AlertResponse? LatestAlert);
