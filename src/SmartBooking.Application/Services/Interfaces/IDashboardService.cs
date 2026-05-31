using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IDashboardService
{
    Task<DashboardSummaryDto> GetSummaryAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<AppointmentsByDayDto>> GetAppointmentsByDayAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RevenueByServiceDto>> GetRevenueByServiceAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TopServiceDto>> GetTopServicesAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TechnicianPerformanceDto>> GetTechnicianPerformanceAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
