using FamilyShield.Models;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Data;

// Ponte entre o C# e o banco. Cada entidade vira um DbSet<T> aqui,
// e cada DbSet vira uma tabela.
public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(entity =>
        {
            entity.Property(u => u.FullName).HasMaxLength(100);
            entity.Property(u => u.Phone).HasMaxLength(11);
            entity.Property(u => u.Email).HasMaxLength(254);
            entity.Property(u => u.Keyword).HasMaxLength(50);
        });
    }
}
