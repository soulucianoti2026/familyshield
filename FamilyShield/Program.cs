using System.Text.Json.Serialization;
using FamilyShield.Data;
using FamilyShield.Exceptions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi;

var builder = WebApplication.CreateBuilder(args);

// Enums viram texto no JSON ("High", "FakeRelative"), como no contrato.
builder.Services.AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));

// A connection string nunca fica no código: user-secrets no desenvolvimento,
// variável de ambiente (vinda do AWS Secrets Manager) em produção.
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException(
        "Connection string 'DefaultConnection' not found. Configure it with user-secrets.");

builder.Services.AddDbContext<AppDbContext>(options => options.UseNpgsql(connectionString));

builder.Services.AddScoped<IUserService, UserService>();
builder.Services.AddScoped<IEmergencyContactService, EmergencyContactService>();
builder.Services.AddScoped<IAnalysisService, AnalysisService>();
builder.Services.AddScoped<IAlertService, AlertService>();
builder.Services.AddScoped<IHomeService, HomeService>();
builder.Services.AddSingleton<IRiskAnalysisService, RiskAnalysisService>();

// Erros viram ProblemDetails (RFC 7807), inclusive o 500, sem expor detalhes internos.
builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<ApiExceptionHandler>();

// A API só CONFERE o JWT do login anônimo do Supabase. Com o Authority, as chaves públicas
// (JWKS) são descobertas e renovadas sozinhas: nenhum segredo é necessário.
var supabaseUrl = builder.Configuration["Supabase:ProjectUrl"]
    ?? throw new InvalidOperationException("Setting 'Supabase:ProjectUrl' not found.");
var supabaseIssuer = $"{supabaseUrl.TrimEnd('/')}/auth/v1";

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Authority = supabaseIssuer;
        options.TokenValidationParameters.ValidIssuer = supabaseIssuer;
        options.TokenValidationParameters.ValidAudience = "authenticated";
    });

// Todo endpoint exige token por padrão; rotas públicas (/health) usam [AllowAnonymous].
// Assim, esquecer o [Authorize] nunca deixa uma rota aberta.
builder.Services.AddAuthorizationBuilder()
    .SetFallbackPolicy(new AuthorizationPolicyBuilder().RequireAuthenticatedUser().Build());

// Swagger só no desenvolvimento. O botão "Authorize" recebe o JWT do login anônimo do Supabase.
if (builder.Environment.IsDevelopment())
{
    builder.Services.AddEndpointsApiExplorer();
    builder.Services.AddSwaggerGen(options =>
    {
        options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
        {
            Type = SecuritySchemeType.Http,
            Scheme = "bearer",
            BearerFormat = "JWT",
            Description = "Access token do login anônimo do Supabase."
        });
        options.AddSecurityRequirement(document => new OpenApiSecurityRequirement
        {
            [new OpenApiSecuritySchemeReference("Bearer", document)] = []
        });
    });
}

var app = builder.Build();

app.UseExceptionHandler();

// Em produção o TLS termina no App Runner/API Gateway, e o container só recebe HTTP.
if (app.Environment.IsDevelopment())
{
    app.UseHttpsRedirection();
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

// Verificação de saúde do App Runner: pública e sem tocar no banco.
app.MapGet("/health", () => Results.Ok(new { status = "ok" })).AllowAnonymous();

app.Run();
