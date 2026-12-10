using FamilyShield.Dtos;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

[ApiController]
[Route("api/me")]
public class MeController(IUserService userService) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<UserResponse>> Get()
    {
        var user = await userService.GetAsync(User.GetUserId());
        return user is null ? NotFound() : Ok(user);
    }

    [HttpPut]
    public async Task<ActionResult<UserResponse>> Put(UpdateUserRequest request) =>
        Ok(await userService.SaveAsync(User.GetUserId(), request));
}
