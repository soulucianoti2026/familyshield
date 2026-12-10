using FamilyShield.Dtos;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

// Dados do usuário logado. Sempre age sobre o dono do token, nunca sobre um id vindo da URL.
[ApiController]
[Route("api/me")]
public class MeController(IUserService userService) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<UserResponse>> Get()
    {
        var user = await userService.GetAsync(User.GetUserId());

        // 404 diz ao app que o perfil ainda não existe e que deve mostrar a tela de cadastro.
        return user is null ? NotFound() : Ok(user);
    }

    [HttpPut]
    public async Task<ActionResult<UserResponse>> Put(UpdateUserRequest request) =>
        Ok(await userService.SaveAsync(User.GetUserId(), request));
}
