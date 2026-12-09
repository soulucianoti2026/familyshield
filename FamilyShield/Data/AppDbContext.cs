using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Data;

// Ponte entre o C# e o banco. Cada entidade vira um DbSet<T> aqui,
// e cada DbSet vira uma tabela. Ainda não há entidades: elas virão do contrato da API.
public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
}
