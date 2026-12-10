using System.ComponentModel.DataAnnotations;

namespace FamilyShield.Dtos;

public class AnalyzeLinkRequest
{
    [Required, StringLength(2048)]
    public string Url { get; set; } = string.Empty;

    [StringLength(5000)]
    public string? MessageText { get; set; }

    [StringLength(30)]
    public string? Channel { get; set; }
}
