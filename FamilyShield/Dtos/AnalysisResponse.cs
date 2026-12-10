using FamilyShield.Models;

namespace FamilyShield.Dtos;

// Detail (trecho do texto) só vem na resposta do POST; depois da análise a API não guarda o texto.
public record SignalResponse(string Key, string Title, string? Detail);

public record AnalysisResponse(
    Guid Id,
    AnalysisType Type,
    int RiskScore,
    RiskLevel RiskLevel,
    ScamType ScamType,
    string Headline,
    string Summary,
    string? Channel,
    string? Domain,
    List<SignalResponse> Signals,
    DateTime CreatedAt);

public record AnalysisSummaryResponse(
    Guid Id,
    AnalysisType Type,
    int RiskScore,
    RiskLevel RiskLevel,
    string Headline,
    DateTime CreatedAt);

public record PagedResponse<T>(List<T> Items, int Page, int PageSize, int TotalItems);
