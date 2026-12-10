using System.ComponentModel.DataAnnotations;
using FamilyShield.Support;

namespace FamilyShield.Dtos;

public class EmergencyContactRequest
{
    [Required, StringLength(100, MinimumLength = 2)]
    public string Name { get; set; } = string.Empty;

    [Required, RegularExpression(PhoneNumber.Pattern, ErrorMessage = "Phone must be a Brazilian mobile number with area code.")]
    public string Phone { get; set; } = string.Empty;

    [StringLength(50)]
    public string? Relationship { get; set; }
}
