using FamilyShield.Dtos;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

// TEMPORÁRIO (Passo 3): serve só para provar que a validação do token do Supabase funciona.
// Não faz parte do contrato da API e será removido no Passo 4, quando o GET /api/me existir.
[ApiController]
[Route("api/dev")]
public class DevController(IWebHostEnvironment environment) : ControllerBase
{
    [HttpGet("whoami")]
    public ActionResult<WhoAmIResponse> WhoAmI()
    {
        // Fora do ambiente de desenvolvimento a rota simplesmente não existe.
        if (!environment.IsDevelopment())
        {
            return NotFound();
        }

        // "sub" é o id do usuário dentro do Supabase. "is_anonymous" vem no token do login anônimo.
        var userId = User.FindFirst("sub")?.Value;
        var isAnonymous = User.FindFirst("is_anonymous")?.Value == "true";

        return Ok(new WhoAmIResponse(userId, isAnonymous));
    }
}
