using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/notifications")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly INotificationService _notificationService;

    public NotificationsController(INotificationService notificationService)
    {
        _notificationService = notificationService;
    }

    /// <summary>Returns paginated notifications for the current user.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<NotificationDto>>> GetAll(
        [FromQuery] NotificationFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _notificationService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns notification details by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<NotificationDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var notification = await _notificationService.GetByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (notification is null)
        {
            return NotFound();
        }

        return Ok(notification);
    }

    /// <summary>Marks a notification as read.</summary>
    [HttpPost("{id:guid}/mark-read")]
    public async Task<ActionResult<NotificationDto>> MarkRead(Guid id, CancellationToken cancellationToken)
    {
        var notification = await _notificationService.MarkAsReadAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(notification);
    }

    /// <summary>Marks all notifications as read for the current user.</summary>
    [HttpPost("mark-all-read")]
    public async Task<ActionResult<object>> MarkAllRead(CancellationToken cancellationToken)
    {
        var count = await _notificationService.MarkAllAsReadAsync(GetCurrentUser(), cancellationToken);
        return Ok(new { markedCount = count });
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
