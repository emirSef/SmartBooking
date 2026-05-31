using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class DashboardService : IDashboardService
{
    private readonly IStatisticsRepository _statisticsRepository;

    public DashboardService(IStatisticsRepository statisticsRepository)
    {
        _statisticsRepository = statisticsRepository;
    }

    public async Task<DashboardSummaryDto> GetSummaryAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var data = await _statisticsRepository.GetDashboardSummaryAsync(MapFilter(filter), cancellationToken);
        return MapSummary(data);
    }

    public async Task<IReadOnlyList<AppointmentsByDayDto>> GetAppointmentsByDayAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var data = await _statisticsRepository.GetAppointmentsByDayAsync(MapFilter(filter), cancellationToken);
        return data.Select(x => new AppointmentsByDayDto { Date = x.Date, Count = x.Count }).ToList();
    }

    public async Task<IReadOnlyList<RevenueByServiceDto>> GetRevenueByServiceAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var data = await _statisticsRepository.GetRevenueByServiceAsync(MapFilter(filter), cancellationToken);
        return data.Select(x => new RevenueByServiceDto
        {
            ServiceId = x.ServiceId,
            ServiceName = x.ServiceName,
            Revenue = x.Revenue,
            PaymentCount = x.PaymentCount
        }).ToList();
    }

    public async Task<IReadOnlyList<TopServiceDto>> GetTopServicesAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var data = await _statisticsRepository.GetTopServicesAsync(MapFilter(filter), cancellationToken);
        return data.Select(x => new TopServiceDto
        {
            ServiceId = x.ServiceId,
            ServiceName = x.ServiceName,
            CompletedCount = x.CompletedCount,
            AverageRating = x.AverageRating,
            ReviewCount = x.ReviewCount
        }).ToList();
    }

    public async Task<IReadOnlyList<TechnicianPerformanceDto>> GetTechnicianPerformanceAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var data = await _statisticsRepository.GetTechnicianPerformanceAsync(MapFilter(filter), cancellationToken);
        return MapTechnicianPerformance(data);
    }

    private static void EnsureAdmin(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can access dashboard statistics.");
        }
    }

    private static ReportFilter MapFilter(ReportFilterRequest filter)
    {
        return new ReportFilter
        {
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            ServiceId = filter.ServiceId,
            TechnicianId = filter.TechnicianId,
            StatusId = filter.StatusId,
            PaymentStatusId = filter.PaymentStatusId
        };
    }

    private static DashboardSummaryDto MapSummary(DashboardSummaryData data)
    {
        return new DashboardSummaryDto
        {
            TotalAppointments = data.TotalAppointments,
            PendingAppointments = data.PendingAppointments,
            ConfirmedAppointments = data.ConfirmedAppointments,
            CompletedAppointments = data.CompletedAppointments,
            CancelledAppointments = data.CancelledAppointments,
            TotalRevenue = data.TotalRevenue,
            PaidAppointmentsCount = data.PaidAppointmentsCount,
            ActiveServicesCount = data.ActiveServicesCount,
            ActiveTechniciansCount = data.ActiveTechniciansCount,
            AverageCustomerRating = data.AverageCustomerRating
        };
    }

    private static IReadOnlyList<TechnicianPerformanceDto> MapTechnicianPerformance(
        IReadOnlyList<TechnicianPerformanceData> data)
    {
        return data.Select(x => new TechnicianPerformanceDto
        {
            TechnicianId = x.TechnicianId,
            TechnicianName = x.TechnicianName,
            AssignedAppointmentsCount = x.AssignedAppointmentsCount,
            CompletedAppointmentsCount = x.CompletedAppointmentsCount,
            CancellationCount = x.CancellationCount,
            CompletionRate = x.CompletionRate
        }).ToList();
    }
}
