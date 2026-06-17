using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ReportService : IReportService
{
    private readonly IStatisticsRepository _statisticsRepository;
    private readonly IPdfReportGenerator _pdfReportGenerator;

    public ReportService(
        IStatisticsRepository statisticsRepository,
        IPdfReportGenerator pdfReportGenerator)
    {
        _statisticsRepository = statisticsRepository;
        _pdfReportGenerator = pdfReportGenerator;
    }

    public async Task<AppointmentsReportDto> GetAppointmentsReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var rows = await _statisticsRepository.GetAppointmentsReportAsync(MapFilter(filter), cancellationToken);

        return new AppointmentsReportDto
        {
            GeneratedAt = DateTime.UtcNow,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            TotalAppointments = rows.Count,
            Items = rows.Select(x => new AppointmentReportRowDto
            {
                AppointmentId = x.AppointmentId,
                CustomerName = x.CustomerName,
                ServiceName = x.ServiceName,
                TechnicianName = x.TechnicianName,
                StatusName = x.StatusName,
                StartAt = x.StartAt,
                PaymentAmount = x.PaymentAmount,
                PaymentStatusName = x.PaymentStatusName
            }).ToList()
        };
    }

    public async Task<RevenueReportDto> GetRevenueReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var rows = await _statisticsRepository.GetRevenueReportAsync(MapFilter(filter), cancellationToken);

        // All payment rows store the display amount in KM, so summing them is
        // safe. Guard anyway: never silently add up mixed currencies.
        var currencies = rows.Select(x => x.Currency).Distinct().ToList();
        var totalCurrency = currencies.Count switch
        {
            0 => "KM",
            1 => currencies[0],
            _ => throw new ValidationException(
                "Revenue rows contain mixed currencies and cannot be summed into a single total.")
        };

        return new RevenueReportDto
        {
            GeneratedAt = DateTime.UtcNow,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            TotalRevenue = rows.Sum(x => x.Amount),
            Currency = totalCurrency,
            TotalPayments = rows.Count,
            Items = rows.Select(x => new RevenueReportRowDto
            {
                PaymentId = x.PaymentId,
                ServiceName = x.ServiceName,
                CustomerName = x.CustomerName,
                Amount = x.Amount,
                Currency = x.Currency,
                PaidAt = x.PaidAt,
                PaymentMethodName = x.PaymentMethodName
            }).ToList()
        };
    }

    public async Task<TechnicianPerformanceReportDto> GetTechnicianPerformanceReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var rows = await _statisticsRepository.GetTechnicianPerformanceReportAsync(MapFilter(filter), cancellationToken);

        return new TechnicianPerformanceReportDto
        {
            GeneratedAt = DateTime.UtcNow,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Items = rows.Select(x => new TechnicianPerformanceDto
            {
                TechnicianId = x.TechnicianId,
                TechnicianName = x.TechnicianName,
                AssignedAppointmentsCount = x.AssignedAppointmentsCount,
                CompletedAppointmentsCount = x.CompletedAppointmentsCount,
                CancellationCount = x.CancellationCount,
                CompletionRate = x.CompletionRate
            }).ToList()
        };
    }

    public async Task<ServicePopularityReportDto> GetServicePopularityReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);
        var rows = await _statisticsRepository.GetServicePopularityReportAsync(MapFilter(filter), cancellationToken);

        return new ServicePopularityReportDto
        {
            GeneratedAt = DateTime.UtcNow,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Items = rows.Select(x => new ServicePopularityRowDto
            {
                ServiceId = x.ServiceId,
                ServiceName = x.ServiceName,
                CompletedAppointmentsCount = x.CompletedAppointmentsCount,
                TotalAppointmentsCount = x.TotalAppointmentsCount,
                AverageRating = x.AverageRating,
                ReviewCount = x.ReviewCount
            }).ToList()
        };
    }

    public async Task<byte[]> GenerateAppointmentsPdfAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var report = await GetAppointmentsReportAsync(filter, currentUser, cancellationToken);
        return _pdfReportGenerator.GenerateAppointmentsReport(report);
    }

    public async Task<byte[]> GenerateRevenuePdfAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var report = await GetRevenueReportAsync(filter, currentUser, cancellationToken);
        return _pdfReportGenerator.GenerateRevenueReport(report);
    }

    private static void EnsureAdmin(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can access reports.");
        }
    }

    private static ReportFilter MapFilter(ReportFilterRequest filter)
    {
        return BusinessFilterMapper.ToReportFilter(filter);
    }
}
