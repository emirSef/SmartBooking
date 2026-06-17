using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/users")]
[Authorize]
public class UsersController : ControllerBase
{
    private readonly IUserProfileService _userProfileService;

    public UsersController(IUserProfileService userProfileService)
    {
        _userProfileService = userProfileService;
    }

    /// <summary>Returns the current user's profile from the server.</summary>
    [HttpGet("me")]
    public async Task<ActionResult<UserProfileDto>> GetMe(CancellationToken cancellationToken)
    {
        var profile = await _userProfileService.GetMeAsync(GetUserId(), cancellationToken);
        return Ok(profile);
    }

    /// <summary>Updates the current user's profile on the server.</summary>
    [HttpPut("me")]
    public async Task<ActionResult<UserProfileDto>> UpdateMe(
        [FromBody] UpdateProfileRequest request,
        CancellationToken cancellationToken)
    {
        var profile = await _userProfileService.UpdateMeAsync(GetUserId(), request, cancellationToken);
        return Ok(profile);
    }

    /// <summary>Admin: paginated list of users with search and role/active filters.</summary>
    [Authorize(Roles = "Admin")]
    [HttpGet]
    public async Task<ActionResult<PagedResult<UserProfileDto>>> GetAll(
        [FromQuery] UserFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _userProfileService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Admin: updates basic user data.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<UserProfileDto>> Update(
        Guid id,
        [FromBody] AdminUpdateUserRequest request,
        CancellationToken cancellationToken)
    {
        var profile = await _userProfileService.AdminUpdateAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(profile);
    }

    /// <summary>Admin: activates a user account.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/activate")]
    public async Task<ActionResult<UserProfileDto>> Activate(Guid id, CancellationToken cancellationToken)
    {
        var profile = await _userProfileService.SetActiveAsync(id, true, GetCurrentUser(), cancellationToken);
        return Ok(profile);
    }

    /// <summary>Admin: deactivates a user account.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/deactivate")]
    public async Task<ActionResult<UserProfileDto>> Deactivate(Guid id, CancellationToken cancellationToken)
    {
        var profile = await _userProfileService.SetActiveAsync(id, false, GetCurrentUser(), cancellationToken);
        return Ok(profile);
    }

    private Guid GetUserId()
    {
        var userIdClaim = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException("User id claim is missing.");
        return Guid.Parse(userIdClaim);
    }

    private CurrentUserContext GetCurrentUser()
    {
        return new CurrentUserContext
        {
            UserId = GetUserId(),
            Roles = User.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList()
        };
    }
}
