using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class ChatMessage : BaseEntity
{
    public Guid ChatSessionId { get; set; }
    public bool IsFromUser { get; set; }
    public string Content { get; set; } = string.Empty;

    public ChatSession ChatSession { get; set; } = null!;
}
