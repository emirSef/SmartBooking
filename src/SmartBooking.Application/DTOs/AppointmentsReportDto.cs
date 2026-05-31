namespace SmartBooking.Application.DTOs;

public class AppointmentsReportDto
{
    public DateTime GeneratedAt { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int TotalAppointments { get; set; }
    public IReadOnlyList<AppointmentReportRowDto> Items { get; set; } = Array.Empty<AppointmentReportRowDto>();
}

public class AppointmentReportRowDto
{
    public Guid AppointmentId { get; set; }
    public string CustomerName { get; set; } = string.Empty;
    public string ServiceName { get; set; } = string.Empty;
    public string? TechnicianName { get; set; }
    public string StatusName { get; set; } = string.Empty;
    public DateTime StartAt { get; set; }
    public decimal? PaymentAmount { get; set; }
    public string? PaymentStatusName { get; set; }
}
