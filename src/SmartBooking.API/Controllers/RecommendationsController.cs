using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/recommendations")]
[Authorize]
public class RecommendationsController : ControllerBase
{
    private readonly IRecommendationService _recommendationService;

    public RecommendationsController(IRecommendationService recommendationService)
    {
        _recommendationService = recommendationService;
    }

    /// <summary>Returns the latest recommendations for the current customer.</summary>
    [HttpGet]
    public async Task<ActionResult<RecommendationDto>> GetRecommendations(CancellationToken cancellationToken)
    {
        var result = await _recommendationService.GetRecommendationsAsync(GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns recommended services for the current customer.</summary>
    [HttpGet("services")]
    public async Task<ActionResult<IReadOnlyList<RecommendedServiceDto>>> GetRecommendedServices(
        CancellationToken cancellationToken)
    {
        var result = await _recommendationService.GetRecommendedServicesAsync(GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Generates and stores new recommendations for the current customer.</summary>
    [HttpPost("generate")]
    public async Task<ActionResult<RecommendationDto>> Generate(
        [FromBody] GenerateRecommendationRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _recommendationService.GenerateAsync(request, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns paginated recommendation logs.</summary>
    [HttpGet("logs")]
    public async Task<ActionResult<PagedResult<RecommendationLogDto>>> GetLogs(
        [FromQuery] RecommendationFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _recommendationService.GetLogsAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    private CurrentUserContext GetCurrentUser()
    {
        var userIdClaim = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException("User id claim is missing.");

        return new CurrentUserContext
        {
            UserId = Guid.Parse(userIdClaim),
            Roles = User.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList()
        };
    }
}
