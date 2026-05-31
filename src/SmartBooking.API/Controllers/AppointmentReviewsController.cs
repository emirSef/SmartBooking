using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/appointments/{appointmentId:guid}/review")]
[Authorize]
public class AppointmentReviewsController : ControllerBase
{
    private readonly IReviewService _reviewService;

    public AppointmentReviewsController(IReviewService reviewService)
    {
        _reviewService = reviewService;
    }

    /// <summary>Creates a review for a completed appointment.</summary>
    [HttpPost]
    public async Task<ActionResult<ReviewDetailsDto>> Create(
        Guid appointmentId,
        [FromBody] CreateReviewRequest request,
        CancellationToken cancellationToken)
    {
        var review = await _reviewService.CreateForAppointmentAsync(
            appointmentId,
            request,
            GetCurrentUser(),
            cancellationToken);

        return CreatedAtAction(
            nameof(ReviewsController.GetById),
            "Reviews",
            new { id = review.Id },
            review);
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
