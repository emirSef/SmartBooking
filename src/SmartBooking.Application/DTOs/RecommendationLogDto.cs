namespace SmartBooking.Application.DTOs;

public class RecommendationLogDto
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string UserName { get; set; } = string.Empty;
    public Guid? ServiceId { get; set; }
    public string? ServiceName { get; set; }
    public string RecommendationType { get; set; } = string.Empty;
    public decimal? Score { get; set; }
    public string? Context { get; set; }
    public DateTime CreatedAt { get; set; }
}
