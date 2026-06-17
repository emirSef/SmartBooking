using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ChatService : IChatService
{
    private const int MaxMessageLength = 4000;

    private readonly IChatSessionRepository _sessionRepository;
    private readonly IChatMessageRepository _messageRepository;
    private readonly IChatAssistantService _assistantService;
    private readonly IUserRepository _userRepository;

    public ChatService(
        IChatSessionRepository sessionRepository,
        IChatMessageRepository messageRepository,
        IChatAssistantService assistantService,
        IUserRepository userRepository)
    {
        _sessionRepository = sessionRepository;
        _messageRepository = messageRepository;
        _assistantService = assistantService;
        _userRepository = userRepository;
    }

    public async Task<PagedResult<ChatSessionDto>> GetSessionsAsync(
        ChatSessionFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessChat(currentUser);

        var queryFilter = BuildSessionQueryFilter(filter, currentUser);
        var (items, totalCount) = await _sessionRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<ChatSessionDto>
        {
            Items = items.Select(MapSessionToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<ChatSessionDto?> GetSessionByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessChat(currentUser);

        var session = await _sessionRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (session is null)
        {
            return null;
        }

        EnsureCanAccessSession(session, currentUser);
        return MapSessionToDto(session);
    }

    public async Task<ChatSessionDto> CreateSessionAsync(
        CreateChatSessionRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanCreateSession(currentUser);

        var user = await _userRepository.GetByIdAsync(currentUser.UserId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        var now = DateTime.UtcNow;
        var session = new ChatSession
        {
            Id = Guid.NewGuid(),
            UserId = user.Id,
            StartedAt = now,
            IsActive = true,
            CreatedAt = now
        };

        await _sessionRepository.AddAsync(session, cancellationToken);
        await _sessionRepository.SaveChangesAsync(cancellationToken);

        if (!string.IsNullOrWhiteSpace(request.InitialMessage))
        {
            await SendMessageAsync(
                session.Id,
                new SendChatMessageRequest { Content = request.InitialMessage },
                currentUser,
                cancellationToken);
        }

        var created = await _sessionRepository.GetDetailsByIdAsync(session.Id, cancellationToken);
        return MapSessionToDto(created!);
    }

    public async Task<PagedResult<ChatMessageDto>> GetMessagesAsync(
        Guid sessionId,
        int page,
        int pageSize,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessChat(currentUser);

        var session = await _sessionRepository.GetDetailsByIdAsync(sessionId, cancellationToken)
            ?? throw new NotFoundException("Chat session not found.");

        EnsureCanAccessSession(session, currentUser);

        var normalizedPage = page < 1 ? 1 : page;
        var normalizedPageSize = pageSize < 1 ? 50 : pageSize > 200 ? 200 : pageSize;

        var (messages, totalCount) = await _messageRepository.GetPagedBySessionIdAsync(
            sessionId, normalizedPage, normalizedPageSize, cancellationToken);

        return new PagedResult<ChatMessageDto>
        {
            Items = messages.Select(MapMessageToDto).ToList(),
            Page = normalizedPage,
            PageSize = normalizedPageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)normalizedPageSize)
        };
    }

    public async Task<SendChatMessageResponse> SendMessageAsync(
        Guid sessionId,
        SendChatMessageRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessChat(currentUser);
        ValidateMessageContent(request.Content);

        var session = await _sessionRepository.GetDetailsByIdAsync(sessionId, cancellationToken)
            ?? throw new NotFoundException("Chat session not found.");

        EnsureCanAccessSession(session, currentUser);

        if (!session.IsActive)
        {
            throw new ValidationException("Cannot send messages to a closed chat session.");
        }

        var now = DateTime.UtcNow;
        var userMessage = new ChatMessage
        {
            Id = Guid.NewGuid(),
            ChatSessionId = sessionId,
            IsFromUser = true,
            Content = request.Content.Trim(),
            CreatedAt = now
        };

        var assistantResult = await _assistantService.GenerateResponseAsync(
            userMessage.Content,
            currentUser,
            cancellationToken);

        var assistantMessage = new ChatMessage
        {
            Id = Guid.NewGuid(),
            ChatSessionId = sessionId,
            IsFromUser = false,
            Content = assistantResult.Content,
            CreatedAt = DateTime.UtcNow
        };

        await _messageRepository.AddAsync(userMessage, cancellationToken);
        await _messageRepository.AddAsync(assistantMessage, cancellationToken);
        await _messageRepository.SaveChangesAsync(cancellationToken);

        return new SendChatMessageResponse
        {
            UserMessage = MapMessageToDto(userMessage),
            AssistantMessage = MapMessageToDto(assistantMessage),
            RecommendedService = assistantResult.RecommendedService
        };
    }

    public async Task<ChatSessionDto> CloseSessionAsync(
        Guid sessionId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessChat(currentUser);

        var session = await _sessionRepository.GetDetailsByIdAsync(sessionId, cancellationToken)
            ?? throw new NotFoundException("Chat session not found.");

        EnsureCanAccessSession(session, currentUser);

        if (session.IsActive)
        {
            session.IsActive = false;
            session.EndedAt = DateTime.UtcNow;
            session.UpdatedAt = DateTime.UtcNow;
            _sessionRepository.Update(session);
            await _sessionRepository.SaveChangesAsync(cancellationToken);
        }

        var updated = await _sessionRepository.GetDetailsByIdAsync(sessionId, cancellationToken);
        return MapSessionToDto(updated!);
    }

    private static ChatSessionQueryFilter BuildSessionQueryFilter(
        ChatSessionFilterRequest filter,
        CurrentUserContext currentUser)
    {
        var queryFilter = new ChatSessionQueryFilter
        {
            IsActive = filter.IsActive,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Page = filter.Page,
            PageSize = filter.PageSize
        };

        if (currentUser.IsAdmin)
        {
            queryFilter.UserId = filter.UserId;
        }
        else
        {
            queryFilter.UserId = currentUser.UserId;
        }

        return queryFilter;
    }

    private static void EnsureCanAccessChat(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot use the customer chatbot.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to access chat sessions.");
        }
    }

    private static void EnsureCanCreateSession(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot create customer chatbot sessions.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to create chat sessions.");
        }
    }

    private static void EnsureCanAccessSession(ChatSession session, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return;
        }

        if (session.UserId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to access this chat session.");
    }

    private static void ValidateMessageContent(string content)
    {
        if (string.IsNullOrWhiteSpace(content))
        {
            throw new ValidationException("Message content is required.");
        }

        if (content.Length > MaxMessageLength)
        {
            throw new ValidationException($"Message content cannot exceed {MaxMessageLength} characters.");
        }
    }

    private static ChatSessionDto MapSessionToDto(ChatSession session)
    {
        return new ChatSessionDto
        {
            Id = session.Id,
            UserId = session.UserId,
            UserName = $"{session.User.FirstName} {session.User.LastName}".Trim(),
            StartedAt = session.StartedAt,
            EndedAt = session.EndedAt,
            IsActive = session.IsActive,
            MessageCount = session.Messages.Count,
            CreatedAt = session.CreatedAt
        };
    }

    private static ChatMessageDto MapMessageToDto(ChatMessage message)
    {
        return new ChatMessageDto
        {
            Id = message.Id,
            ChatSessionId = message.ChatSessionId,
            IsFromUser = message.IsFromUser,
            Content = message.Content,
            CreatedAt = message.CreatedAt
        };
    }
}
