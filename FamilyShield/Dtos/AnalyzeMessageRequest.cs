using System.ComponentModel.DataAnnotations;

namespace FamilyShield.Dtos;

public class AnalyzeMessageRequest
{
    [Required, StringLength(5000, MinimumLength = 1)]
    public string Text { get; set; } = string.Empty;

    [StringLength(30)]
    public string? Channel { get; set; }

    // Aceito por contrato, mas não usado nem guardado.
    [StringLength(100)]
    public string? Sender { get; set; }
}
