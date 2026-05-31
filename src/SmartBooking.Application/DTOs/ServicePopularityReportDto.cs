namespace SmartBooking.Application.DTOs;

public class ServicePopularityReportDto
{
    public DateTime GeneratedAt { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public IReadOnlyList<ServicePopularityRowDto> Items { get; set; } = Array.Empty<ServicePopularityRowDto>();
}

public class ServicePopularityRowDto
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public int CompletedAppointmentsCount { get; set; }
    public int TotalAppointmentsCount { get; set; }
    public double? AverageRating { get; set; }
    public int ReviewCount { get; set; }
}
