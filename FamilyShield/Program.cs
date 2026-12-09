using FamilyShield.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// Controllers: cada endpoint fica em uma classe na pasta Controllers.
builder.Services.AddControllers();

// A connection string vem da configuração, nunca do código:
// no desenvolvimento, de user-secrets; em produção, de variável de ambiente
// (alimentada pelo AWS Secrets Manager). O código é o mesmo nos dois casos.
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException(
        "Connection string 'DefaultConnection' not found. Configure it with user-secrets.");

builder.Services.AddDbContext<AppDbContext>(options => options.UseNpgsql(connectionString));

var app = builder.Build();

app.UseHttpsRedirection();

app.MapControllers();

app.Run();
