using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/chat/sessions")]
[Authorize]
public class ChatSessionsController : ControllerBase
{
    private readonly IChatService _chatService;

    public ChatSessionsController(IChatService chatService)
    {
        _chatService = chatService;
    }

    /// <summary>Returns paginated chat sessions for the current user.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<ChatSessionDto>>> GetSessions(
        [FromQuery] ChatSessionFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _chatService.GetSessionsAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns a chat session by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<ChatSessionDto>> GetSessionById(Guid id, CancellationToken cancellationToken)
    {
        var session = await _chatService.GetSessionByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (session is null)
        {
            return NotFound();
        }

        return Ok(session);
    }

    /// <summary>Creates a new chat session for the current customer.</summary>
    [HttpPost]
    public async Task<ActionResult<ChatSessionDto>> CreateSession(
        [FromBody] CreateChatSessionRequest request,
        CancellationToken cancellationToken)
    {
        var session = await _chatService.CreateSessionAsync(request, GetCurrentUser(), cancellationToken);
        return CreatedAtAction(nameof(GetSessionById), new { id = session.Id }, session);
    }

    /// <summary>Returns paginated messages for a chat session ordered by creation time.</summary>
    [HttpGet("{id:guid}/messages")]
    public async Task<ActionResult<PagedResult<ChatMessageDto>>> GetMessages(
        Guid id,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 50,
        CancellationToken cancellationToken = default)
    {
        var messages = await _chatService.GetMessagesAsync(id, page, pageSize, GetCurrentUser(), cancellationToken);
        return Ok(messages);
    }

    /// <summary>Sends a user message and returns the assistant response.</summary>
    [HttpPost("{id:guid}/messages")]
    public async Task<ActionResult<SendChatMessageResponse>> SendMessage(
        Guid id,
        [FromBody] SendChatMessageRequest request,
        CancellationToken cancellationToken)
    {
        var response = await _chatService.SendMessageAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(response);
    }

    /// <summary>Closes an active chat session.</summary>
    [HttpPost("{id:guid}/close")]
    public async Task<ActionResult<ChatSessionDto>> CloseSession(Guid id, CancellationToken cancellationToken)
    {
        var session = await _chatService.CloseSessionAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(session);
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
