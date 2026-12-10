using System.ComponentModel.DataAnnotations;
using FamilyShield.Dtos;
using FamilyShield.Extensions;
using FamilyShield.Services;
using Microsoft.AspNetCore.Mvc;

namespace FamilyShield.Controllers;

[ApiController]
[Route("api/analyses")]
public class AnalysesController(IAnalysisService service) : ControllerBase
{
    [HttpPost("messages")]
    public async Task<ActionResult<AnalysisResponse>> AnalyzeMessage(AnalyzeMessageRequest request)
    {
        var analysis = await service.AnalyzeMessageAsync(User.GetUserId(), request);
        return CreatedAtAction(nameof(Get), new { id = analysis.Id }, analysis);
    }

    [HttpPost("links")]
    public async Task<ActionResult<AnalysisResponse>> AnalyzeLink(AnalyzeLinkRequest request)
    {
        var analysis = await service.AnalyzeLinkAsync(User.GetUserId(), request);
        return CreatedAtAction(nameof(Get), new { id = analysis.Id }, analysis);
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<AnalysisResponse>> Get(Guid id)
    {
        var analysis = await service.GetAsync(User.GetUserId(), id);
        return analysis is null ? NotFound() : Ok(analysis);
    }

    [HttpGet]
    public async Task<ActionResult<PagedResponse<AnalysisSummaryResponse>>> List(
        [FromQuery, Range(1, int.MaxValue)] int page = 1,
        [FromQuery, Range(1, 50)] int pageSize = 20) =>
        Ok(await service.ListAsync(User.GetUserId(), page, pageSize));
}
