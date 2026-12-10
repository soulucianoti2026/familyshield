using FamilyShield.Dtos;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

[ApiController]
[Route("api/emergency-contacts")]
public class EmergencyContactsController(IEmergencyContactService service) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<List<EmergencyContactResponse>>> List() =>
        Ok(await service.ListAsync(User.GetUserId()));

    [HttpPost]
    public async Task<ActionResult<EmergencyContactResponse>> Create(EmergencyContactRequest request)
    {
        var created = await service.CreateAsync(User.GetUserId(), request);
        return Created($"/api/emergency-contacts/{created.Id}", created);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<EmergencyContactResponse>> Update(Guid id, EmergencyContactRequest request)
    {
        var updated = await service.UpdateAsync(User.GetUserId(), id, request);
        return updated is null ? NotFound() : Ok(updated);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id) =>
        await service.DeleteAsync(User.GetUserId(), id) ? NoContent() : NotFound();
}
