namespace SmartBooking.Application.DTOs;

public class TechnicianPerformanceReportDto
{
    public DateTime GeneratedAt { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public IReadOnlyList<TechnicianPerformanceDto> Items { get; set; } = Array.Empty<TechnicianPerformanceDto>();
}
