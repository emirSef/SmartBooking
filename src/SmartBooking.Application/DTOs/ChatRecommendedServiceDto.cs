namespace SmartBooking.Application.DTOs;

public class ChatRecommendedServiceDto
{
    public Guid ServiceId { get; set; }
    public string Name { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int DurationMinutes { get; set; }
    public string Explanation { get; set; } = string.Empty;
}
