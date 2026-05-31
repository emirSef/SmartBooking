namespace SmartBooking.Application.DTOs;

public class RecommendedServiceDto
{
    public Guid ServiceId { get; set; }
    public string Name { get; set; } = string.Empty;
    public Guid ServiceCategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int DurationMinutes { get; set; }
    public double? AverageRating { get; set; }
    public decimal Score { get; set; }
    public string Reason { get; set; } = string.Empty;
    public string RecommendationType { get; set; } = string.Empty;
}
