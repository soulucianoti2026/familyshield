using FamilyShield.Data;
using FamilyShield.Dtos;
using FamilyShield.Exceptions;
using FamilyShield.Models;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Services;

public class AnalysisService(AppDbContext db, IRiskAnalysisService risk) : IAnalysisService
{
    public Task<AnalysisResponse> AnalyzeMessageAsync(Guid userId, AnalyzeMessageRequest request)
    {
        var result = risk.AnalyzeMessage(request.Text);
        return SaveAsync(userId, AnalysisType.Message, result, request.Channel, domain: null);
    }

    public Task<AnalysisResponse> AnalyzeLinkAsync(Guid userId, AnalyzeLinkRequest request)
    {
        var domain = ExtractDomain(request.Url)
            ?? throw new ApiException(StatusCodes.Status400BadRequest, "The url is not a valid web address.");

        var result = risk.AnalyzeLink(request.Url, domain, request.MessageText);
        return SaveAsync(userId, AnalysisType.Link, result, request.Channel, domain);
    }

    public async Task<AnalysisResponse?> GetAsync(Guid userId, Guid id)
    {
        var analysis = await db.Analyses.AsNoTracking().Include(a => a.Signals)
            .FirstOrDefaultAsync(a => a.Id == id && a.UserId == userId);

        // Sem detail: o texto não é guardado.
        return analysis is null ? null : ToResponse(analysis, details: null);
    }

    public async Task<PagedResponse<AnalysisSummaryResponse>> ListAsync(Guid userId, int page, int pageSize)
    {
        var query = db.Analyses.AsNoTracking().Where(a => a.UserId == userId);
        var total = await query.CountAsync();

        var items = await query
            .OrderByDescending(a => a.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .Select(a => new AnalysisSummaryResponse(a.Id, a.Type, a.RiskScore, a.RiskLevel, a.Headline, a.CreatedAt))
            .ToListAsync();

        return new PagedResponse<AnalysisSummaryResponse>(items, page, pageSize, total);
    }

    private async Task<AnalysisResponse> SaveAsync(Guid userId, AnalysisType type, RiskResult result, string? channel, string? domain)
    {
        var analysis = new Analysis
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Type = type,
            RiskScore = result.Score,
            RiskLevel = result.Level,
            ScamType = result.ScamType,
            Headline = result.Headline,
            Summary = result.Summary,
            Channel = string.IsNullOrWhiteSpace(channel) ? null : channel.Trim(),
            Domain = domain,
            CreatedAt = DateTime.UtcNow,
            Signals = result.Signals.Select(s => new AnalysisSignal { Key = s.Key, Title = s.Title }).ToList(),
        };
        db.Analyses.Add(analysis);

        // Risco alto gera o alerta na mesma gravação, para nunca existir um sem o outro.
        if (result.Level == RiskLevel.High)
        {
            db.Alerts.Add(new Alert
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                AnalysisId = analysis.Id,
                RiskLevel = result.Level,
                Title = AlertTitle(type, result.ScamType),
                Summary = result.Summary,
                CreatedAt = analysis.CreatedAt,
            });
        }

        await db.SaveChangesAsync();
        return ToResponse(analysis, result.Signals.ToDictionary(s => s.Key, s => s.Detail));
    }

    private static string AlertTitle(AnalysisType type, ScamType scamType) => scamType switch
    {
        ScamType.FakeRelative => "Alguém diz ser alguém que você conhece",
        ScamType.FakeDelivery => "Entrega com cobrança suspeita",
        _ => type == AnalysisType.Link ? "Link de alto risco" : "Mensagem de alto risco",
    };

    // Só http/https com um domínio de verdade; aceita "bit.ly/x" sem o esquema.
    // Guardamos apenas o domínio, sem "www.".
    private static string? ExtractDomain(string url)
    {
        var text = url.Trim();
        if (!text.Contains("://"))
        {
            text = "https://" + text;
        }

        if (!Uri.TryCreate(text, UriKind.Absolute, out var uri)
            || (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps)
            || uri.HostNameType != UriHostNameType.Dns
            || !uri.Host.Contains('.'))
        {
            return null;
        }

        var host = uri.Host.ToLowerInvariant();
        return host.StartsWith("www.") ? host[4..] : host;
    }

    private static AnalysisResponse ToResponse(Analysis a, Dictionary<string, string?>? details) =>
        new(a.Id, a.Type, a.RiskScore, a.RiskLevel, a.ScamType, a.Headline, a.Summary, a.Channel, a.Domain,
            a.Signals.Select(s => new SignalResponse(s.Key, s.Title, details?.GetValueOrDefault(s.Key))).ToList(),
            a.CreatedAt);
}
