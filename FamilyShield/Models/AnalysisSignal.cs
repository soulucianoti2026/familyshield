namespace FamilyShield.Models;

public class AnalysisSignal
{
    public int Id { get; set; }
    public Guid AnalysisId { get; set; }
    public string Key { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
}
