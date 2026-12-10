using System.ComponentModel.DataAnnotations;

namespace FamilyShield.Dtos;

// Corpo do PUT /api/me. As validações são conferidas automaticamente pelo [ApiController] (400 se falhar).
public class UpdateUserRequest
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string FullName { get; set; } = string.Empty;

    // Celular brasileiro com DDD; aceita máscara, como (47) 99123-4567.
    [Required, RegularExpression(@"^\(?\d{2}\)?\s?9\d{4}-?\d{4}$", ErrorMessage = "Phone must be a Brazilian mobile number with area code.")]
    public string Phone { get; set; } = string.Empty;

    [EmailAddress, StringLength(254)]
    public string? Email { get; set; }

    [Required, StringLength(50, MinimumLength = 3)]
    public string Keyword { get; set; } = string.Empty;
}
