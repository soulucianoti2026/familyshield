namespace FamilyShield.Models;

// Criado automaticamente quando uma análise termina com risco alto.
public class Alert
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public Guid AnalysisId { get; set; }
    public Analysis? Analysis { get; set; }
    public RiskLevel RiskLevel { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Summary { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
}
