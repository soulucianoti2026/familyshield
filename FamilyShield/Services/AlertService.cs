using FamilyShield.Data;
using FamilyShield.Dtos;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Services;

public class AlertService(AppDbContext db) : IAlertService
{
    // Não há tela para fechar alertas, então todos contam como "em aberto".
    public async Task<List<AlertResponse>> ListAsync(Guid userId) =>
        await db.Alerts.AsNoTracking()
            .Where(a => a.UserId == userId)
            .OrderByDescending(a => a.CreatedAt)
            .Take(50)
            .Select(a => new AlertResponse(a.Id, a.AnalysisId, a.RiskLevel, a.Title, a.Summary, a.CreatedAt))
            .ToListAsync();
}
