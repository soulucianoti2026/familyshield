using FamilyShield.Data;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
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

// Um UserService por requisição, junto com o DbContext que ele usa.
builder.Services.AddScoped<FamilyShield.Services.IUserService, FamilyShield.Services.UserService>();

// Autenticação: o app faz o login anônimo no Supabase e recebe um JWT.
// A API apenas CONFERE esse token; não emite token nem guarda senha.
// A URL do projeto não é segredo (as chaves públicas dela são abertas), por isso fica no appsettings.
var supabaseUrl = builder.Configuration["Supabase:ProjectUrl"]
    ?? throw new InvalidOperationException("Setting 'Supabase:ProjectUrl' not found.");
var supabaseIssuer = $"{supabaseUrl.TrimEnd('/')}/auth/v1";

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        // Com o Authority, a biblioteca descobre sozinha o endereço das chaves públicas
        // do Supabase (JWKS), baixa e renova essas chaves. Nenhum segredo é necessário.
        options.Authority = supabaseIssuer;
        options.TokenValidationParameters.ValidIssuer = supabaseIssuer;
        //Todo token de usuário do Supabase (inclusive anônimo) vem com esta audiência.
        options.TokenValidationParameters.ValidAudience = "authenticated";
    });

// Por padrão, TODO endpoint exige token. Endpoints públicos (ex.: /health) precisam
// de [AllowAnonymous]. Assim, esquecer o [Authorize] nunca deixa uma rota aberta.
builder.Services.AddAuthorizationBuilder()
    .SetFallbackPolicy(new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());

var app = builder.Build();

app.UseHttpsRedirection();

// A ordem importa: primeiro identificar quem é (Authentication), depois decidir o que pode (Authorization).
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
