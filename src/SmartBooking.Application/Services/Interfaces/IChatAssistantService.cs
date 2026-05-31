using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;

namespace SmartBooking.Application.Services.Interfaces;

public class ChatAssistantResponse
{
    public string Content { get; set; } = string.Empty;
    public ChatRecommendedServiceDto? RecommendedService { get; set; }
}

public interface IChatAssistantService
{
    Task<ChatAssistantResponse> GenerateResponseAsync(
        string userMessage,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
