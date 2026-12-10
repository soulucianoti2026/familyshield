using FamilyShield.Models;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<EmergencyContact> EmergencyContacts => Set<EmergencyContact>();
    public DbSet<Analysis> Analyses => Set<Analysis>();
    public DbSet<Alert> Alerts => Set<Alert>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(entity =>
        {
            entity.Property(u => u.FullName).HasMaxLength(100);
            entity.Property(u => u.Phone).HasMaxLength(11);
            entity.Property(u => u.Email).HasMaxLength(254);
            entity.Property(u => u.Keyword).HasMaxLength(50);
        });

        modelBuilder.Entity<EmergencyContact>(entity =>
        {
            entity.Property(c => c.Name).HasMaxLength(100);
            entity.Property(c => c.Phone).HasMaxLength(11);
            entity.Property(c => c.Relationship).HasMaxLength(50);
            entity.HasIndex(c => c.UserId);
        });

        // Enums gravados como texto: o banco fica legível e reordenar o enum não corrompe dados.
        modelBuilder.Entity<Analysis>(entity =>
        {
            entity.Property(a => a.Type).HasConversion<string>().HasMaxLength(20);
            entity.Property(a => a.RiskLevel).HasConversion<string>().HasMaxLength(20);
            entity.Property(a => a.ScamType).HasConversion<string>().HasMaxLength(20);
            entity.Property(a => a.Headline).HasMaxLength(200);
            entity.Property(a => a.Summary).HasMaxLength(500);
            entity.Property(a => a.Channel).HasMaxLength(30);
            entity.Property(a => a.Domain).HasMaxLength(255);
            entity.HasIndex(a => new { a.UserId, a.CreatedAt });
        });

        modelBuilder.Entity<AnalysisSignal>(entity =>
        {
            entity.Property(s => s.Key).HasMaxLength(50);
            entity.Property(s => s.Title).HasMaxLength(100);
            entity.HasOne<Analysis>().WithMany(a => a.Signals).HasForeignKey(s => s.AnalysisId);
        });

        modelBuilder.Entity<Alert>(entity =>
        {
            entity.Property(a => a.RiskLevel).HasConversion<string>().HasMaxLength(20);
            entity.Property(a => a.Title).HasMaxLength(100);
            entity.Property(a => a.Summary).HasMaxLength(500);
            entity.HasIndex(a => new { a.UserId, a.CreatedAt });
        });
    }
}
