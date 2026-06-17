namespace SmartBooking.Core.Interfaces;

public class ReportFilter
{
    /// <summary>Inclusive UTC lower bound derived from the selected business calendar day.</summary>
    public DateTime? DateFrom { get; set; }

    /// <summary>Exclusive UTC upper bound derived from the selected business calendar day.</summary>
    public DateTime? DateTo { get; set; }
    public Guid? ServiceId { get; set; }
    public Guid? TechnicianId { get; set; }
    public int? StatusId { get; set; }
    public int? PaymentStatusId { get; set; }
}

public class DashboardSummaryData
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

public class AppointmentsByDayData
{
    public DateTime Date { get; set; }
    public int Count { get; set; }
}

public class RevenueByServiceData
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public decimal Revenue { get; set; }
    public int PaymentCount { get; set; }
}

public class TopServiceData
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public int CompletedCount { get; set; }
    public double? AverageRating { get; set; }
    public int ReviewCount { get; set; }
}

public class TechnicianPerformanceData
{
    public Guid TechnicianId { get; set; }
    public string TechnicianName { get; set; } = string.Empty;
    public int AssignedAppointmentsCount { get; set; }
    public int CompletedAppointmentsCount { get; set; }
    public int CancellationCount { get; set; }
    public decimal CompletionRate { get; set; }
}

public class AppointmentReportRowData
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

public class RevenueReportRowData
{
    public Guid PaymentId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public string CustomerName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "KM";
    public DateTime? PaidAt { get; set; }
    public string PaymentMethodName { get; set; } = string.Empty;
}

public class ServicePopularityRowData
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public int CompletedAppointmentsCount { get; set; }
    public int TotalAppointmentsCount { get; set; }
    public double? AverageRating { get; set; }
    public int ReviewCount { get; set; }
}

public interface IStatisticsRepository
{
    Task<DashboardSummaryData> GetDashboardSummaryAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<AppointmentsByDayData>> GetAppointmentsByDayAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RevenueByServiceData>> GetRevenueByServiceAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TopServiceData>> GetTopServicesAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TechnicianPerformanceData>> GetTechnicianPerformanceAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<AppointmentReportRowData>> GetAppointmentsReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RevenueReportRowData>> GetRevenueReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TechnicianPerformanceData>> GetTechnicianPerformanceReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ServicePopularityRowData>> GetServicePopularityReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default);
}
