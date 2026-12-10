using System.ComponentModel.DataAnnotations;
using FamilyShield.Support;

namespace FamilyShield.Dtos;

public class UpdateUserRequest
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string FullName { get; set; } = string.Empty;

    [Required, RegularExpression(PhoneNumber.Pattern, ErrorMessage = "Phone must be a Brazilian mobile number with area code.")]
    public string Phone { get; set; } = string.Empty;

    [EmailAddress, StringLength(254)]
    public string? Email { get; set; }

    [Required, StringLength(50, MinimumLength = 3)]
    public string Keyword { get; set; } = string.Empty;
}
