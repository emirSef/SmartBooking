using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/services/{serviceId:guid}/reviews")]
[Authorize]
public class ServiceReviewsController : ControllerBase
{
    private readonly IReviewService _reviewService;

    public ServiceReviewsController(IReviewService reviewService)
    {
        _reviewService = reviewService;
    }

    /// <summary>Returns paginated reviews for a service. Non-admin users see approved reviews only.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<ReviewDto>>> GetByService(
        Guid serviceId,
        [FromQuery] ReviewFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _reviewService.GetByServiceIdAsync(serviceId, filter, GetCurrentUser(), cancellationToken);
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
