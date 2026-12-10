using FamilyShield.Dtos;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

[ApiController]
[Route("api/home")]
public class HomeController(IHomeService service) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<HomeResponse>> Get() => Ok(await service.GetAsync(User.GetUserId()));
}
