namespace SmartBooking.Application.DTOs;

public class SendChatMessageResponse
{
    public ChatMessageDto UserMessage { get; set; } = null!;
    public ChatMessageDto AssistantMessage { get; set; } = null!;
    public ChatRecommendedServiceDto? RecommendedService { get; set; }
}
