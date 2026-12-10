using FamilyShield.Dtos;

namespace FamilyShield.Services;

public interface IAnalysisService
{
    Task<AnalysisResponse> AnalyzeMessageAsync(Guid userId, AnalyzeMessageRequest request);
    Task<AnalysisResponse> AnalyzeLinkAsync(Guid userId, AnalyzeLinkRequest request);

    // null se a análise não existe ou é de outro usuário.
    Task<AnalysisResponse?> GetAsync(Guid userId, Guid id);
    Task<PagedResponse<AnalysisSummaryResponse>> ListAsync(Guid userId, int page, int pageSize);
}
