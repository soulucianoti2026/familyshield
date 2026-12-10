namespace FamilyShield.Models;

// Perfil do usuário. O Id é o "sub" do JWT do Supabase (não é gerado por nós),
// assim cada token aponta direto para a sua linha, sem tabela de ligação.
public class User
{
    public Guid Id { get; set; }
    public string FullName { get; set; } = string.Empty;

    // Só dígitos (DDD + número), ex.: 47991234567. A máscara fica por conta do app.
    public string Phone { get; set; } = string.Empty;
    public string? Email { get; set; }

    // Palavra-chave que o usuário diz ao contato de segurança. Nunca vai para logs.
    public string Keyword { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
}
