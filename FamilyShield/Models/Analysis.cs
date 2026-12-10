namespace FamilyShield.Models;

// Só o resultado da análise é guardado. O texto da mensagem, o remetente e o link completo
// ficam no aparelho do usuário (decisão de privacidade); do link guardamos apenas o domínio.
public class Analysis
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public AnalysisType Type { get; set; }
    public int RiskScore { get; set; }
    public RiskLevel RiskLevel { get; set; }
    public ScamType ScamType { get; set; }
    public string Headline { get; set; } = string.Empty;
    public string Summary { get; set; } = string.Empty;
    public string? Channel { get; set; }
    public string? Domain { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<AnalysisSignal> Signals { get; set; } = [];
}
