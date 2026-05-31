namespace SmartBooking.Application.DTOs;

public class DashboardSummaryDto
{
    public int TotalAppointments { get; set; }
    public int PendingAppointments { get; set; }
    public int ConfirmedAppointments { get; set; }
    public int CompletedAppointments { get; set; }
    public int CancelledAppointments { get; set; }
    public decimal TotalRevenue { get; set; }
    public int PaidAppointmentsCount { get; set; }
    public int ActiveServicesCount { get; set; }
    public int ActiveTechniciansCount { get; set; }
    public double? AverageCustomerRating { get; set; }
}
