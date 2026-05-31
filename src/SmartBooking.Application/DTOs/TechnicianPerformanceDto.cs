namespace SmartBooking.Application.DTOs;

public class TechnicianPerformanceDto
{
    public Guid TechnicianId { get; set; }
    public string TechnicianName { get; set; } = string.Empty;
    public int AssignedAppointmentsCount { get; set; }
    public int CompletedAppointmentsCount { get; set; }
    public int CancellationCount { get; set; }
    public decimal CompletionRate { get; set; }
}
