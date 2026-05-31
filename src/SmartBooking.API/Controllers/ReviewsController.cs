using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/reviews")]
[Authorize]
public class ReviewsController : ControllerBase
{
    private readonly IReviewService _reviewService;

    public ReviewsController(IReviewService reviewService)
    {
        _reviewService = reviewService;
    }

    /// <summary>Returns paginated reviews. Non-admin users see approved reviews only.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<ReviewDto>>> GetAll(
        [FromQuery] ReviewFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _reviewService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns review details by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<ReviewDetailsDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var review = await _reviewService.GetByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (review is null)
        {
            return NotFound();
        }

        return Ok(review);
    }

    /// <summary>Updates a review. Customers can edit own unapproved reviews; Admin can edit any.</summary>
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<ReviewDetailsDto>> Update(
        Guid id,
        [FromBody] UpdateReviewRequest request,
        CancellationToken cancellationToken)
    {
        var review = await _reviewService.UpdateAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(review);
    }

    /// <summary>Deletes a review. Customers can delete own unapproved reviews; Admin can delete any.</summary>
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, CancellationToken cancellationToken)
    {
        await _reviewService.DeleteAsync(id, GetCurrentUser(), cancellationToken);
        return NoContent();
    }

    /// <summary>Admin approves a review for public visibility.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/approve")]
    public async Task<ActionResult<ReviewDetailsDto>> Approve(Guid id, CancellationToken cancellationToken)
    {
        var review = await _reviewService.ApproveAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(review);
    }

    /// <summary>Admin rejects a review by removing it.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/reject")]
    public async Task<IActionResult> Reject(
        Guid id,
        [FromBody] ModerateReviewRequest? request,
        CancellationToken cancellationToken)
    {
        await _reviewService.RejectAsync(id, request, GetCurrentUser(), cancellationToken);
        return NoContent();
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
