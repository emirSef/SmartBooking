using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IChatService
{
    Task<PagedResult<ChatSessionDto>> GetSessionsAsync(
        ChatSessionFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ChatSessionDto?> GetSessionByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ChatSessionDto> CreateSessionAsync(
        CreateChatSessionRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PagedResult<ChatMessageDto>> GetMessagesAsync(
        Guid sessionId,
        int page,
        int pageSize,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<SendChatMessageResponse> SendMessageAsync(
        Guid sessionId,
        SendChatMessageRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ChatSessionDto> CloseSessionAsync(
        Guid sessionId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
