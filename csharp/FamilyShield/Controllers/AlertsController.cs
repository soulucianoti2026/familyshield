using FamilyShield.Dtos;
using FamilyShield.Exceptions;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

[ApiController]
[Route("api/alerts")]
public class AlertsController(IAlertService service) : ControllerBase
{
    // "open" é o único status que existe; o parâmetro está no contrato por compatibilidade.
    [HttpGet]
    public async Task<ActionResult<List<AlertResponse>>> List([FromQuery] string? status)
    {
        if (status is not null && !status.Equals("open", StringComparison.OrdinalIgnoreCase))
        {
            throw new ApiException(StatusCodes.Status400BadRequest, "The only supported status is 'open'.");
        }

        return Ok(await service.ListAsync(User.GetUserId()));
    }
}
