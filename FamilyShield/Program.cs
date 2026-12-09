var builder = WebApplication.CreateBuilder(args);

// Controllers: cada endpoint fica em uma classe na pasta Controllers.
builder.Services.AddControllers();

var app = builder.Build();

app.UseHttpsRedirection();

app.MapControllers();

app.Run();
