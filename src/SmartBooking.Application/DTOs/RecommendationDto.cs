namespace SmartBooking.Application.DTOs;

public class RecommendationDto
{
    public Guid UserId { get; set; }
    public DateTime? GeneratedAt { get; set; }
    public int TotalCount { get; set; }
    public IReadOnlyList<RecommendedServiceDto> Services { get; set; } = Array.Empty<RecommendedServiceDto>();
}
