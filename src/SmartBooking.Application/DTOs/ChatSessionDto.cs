namespace SmartBooking.Application.DTOs;

public class ChatSessionDto
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string UserName { get; set; } = string.Empty;
    public DateTime StartedAt { get; set; }
    public DateTime? EndedAt { get; set; }
    public bool IsActive { get; set; }
    public int MessageCount { get; set; }
    public DateTime CreatedAt { get; set; }
}
