using FamilyShield.Exceptions;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Exceptions;

// Transforma exceções em ProblemDetails. Erro inesperado vira 500 genérico:
// o detalhe só vai para o log, nunca para o app (pode conter dados sensíveis).
public class ApiExceptionHandler(ILogger<ApiExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext context, Exception exception, CancellationToken ct)
    {
        var problem = new ProblemDetails();

        if (exception is ApiException apiException)
        {
            problem.Status = apiException.StatusCode;
            problem.Title = apiException.Message;
        }
        else
        {
            logger.LogError(exception, "Unhandled exception");
            problem.Status = StatusCodes.Status500InternalServerError;
            problem.Title = "An unexpected error occurred.";
        }

        context.Response.StatusCode = problem.Status.Value;
        await context.Response.WriteAsJsonAsync(problem, ct);
        return true;
    }
}
