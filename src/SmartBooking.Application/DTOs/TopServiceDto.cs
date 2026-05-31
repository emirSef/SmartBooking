namespace SmartBooking.Application.DTOs;

public class TopServiceDto
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public int CompletedCount { get; set; }
    public double? AverageRating { get; set; }
    public int ReviewCount { get; set; }
}
