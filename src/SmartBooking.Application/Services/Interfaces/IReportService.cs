using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IReportService
{
    Task<AppointmentsReportDto> GetAppointmentsReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<RevenueReportDto> GetRevenueReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianPerformanceReportDto> GetTechnicianPerformanceReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ServicePopularityReportDto> GetServicePopularityReportAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<byte[]> GenerateAppointmentsPdfAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<byte[]> GenerateRevenuePdfAsync(
        ReportFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
