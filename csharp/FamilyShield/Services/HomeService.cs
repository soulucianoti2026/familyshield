using FamilyShield.Data;
using FamilyShield.Dtos;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Services;

public class HomeService(AppDbContext db) : IHomeService
{
    // "Hoje" no horário de Brasília (UTC-3 fixo: o Brasil não tem mais horário de verão).
    // Evita depender do tzdata, que não existe na imagem Docker.
    private static readonly TimeSpan BrasiliaOffset = TimeSpan.FromHours(-3);

    public async Task<HomeResponse> GetAsync(Guid userId)
    {
        var todayStartUtc = (DateTime.UtcNow + BrasiliaOffset).Date - BrasiliaOffset;

        var userName = await db.Users.Where(u => u.Id == userId).Select(u => u.FullName).FirstOrDefaultAsync();
        var hasContact = await db.EmergencyContacts.AnyAsync(c => c.UserId == userId);
        var analysesToday = await db.Analyses.CountAsync(a => a.UserId == userId && a.CreatedAt >= todayStartUtc);
        var alertsToday = await db.Alerts.CountAsync(a => a.UserId == userId && a.CreatedAt >= todayStartUtc);

        var latest = await db.Alerts.AsNoTracking()
            .Where(a => a.UserId == userId)
            .OrderByDescending(a => a.CreatedAt)
            .Select(a => new AlertResponse(a.Id, a.AnalysisId, a.RiskLevel, a.Title, a.Summary, a.CreatedAt))
            .FirstOrDefaultAsync();

        // Proteção ativa = perfil criado e ao menos um contato de emergência (definição proposta).
        return new HomeResponse(userName, userName is not null && hasContact, analysesToday, alertsToday, latest);
    }
}
