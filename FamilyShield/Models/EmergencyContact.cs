namespace FamilyShield.Models;

public class EmergencyContact
{
    public Guid Id { get; set; }

    // Sem chave estrangeira para User: o perfil pode não existir ainda quando o app cadastra contatos.
    public Guid UserId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? Relationship { get; set; }
    public DateTime CreatedAt { get; set; }
}
