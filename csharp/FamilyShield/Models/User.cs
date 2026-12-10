namespace FamilyShield.Models;

public class User
{
    // É o "sub" do JWT do Supabase: não geramos id, o token aponta direto para a linha.
    public Guid Id { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? Email { get; set; }

    // Palavra-chave que o usuário diz ao contato de segurança. Nunca pode ir para logs.
    public string Keyword { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}
