using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/reports")]
[Authorize(Roles = "Admin")]
public class ReportsController : ControllerBase
{
    private readonly IReportService _reportService;

    public ReportsController(IReportService reportService)
    {
        _reportService = reportService;
    }

    [HttpGet("appointments")]
    public async Task<IActionResult> GetAppointmentsReport(
        [FromQuery] ReportFilterRequest filter,
        [FromQuery] string? format,
        CancellationToken cancellationToken)
    {
        if (IsPdfFormat(format))
        {
            var pdf = await _reportService.GenerateAppointmentsPdfAsync(filter, GetCurrentUser(), cancellationToken);
            return File(pdf, "application/pdf", $"appointments-report-{DateTime.UtcNow:yyyyMMddHHmmss}.pdf");
        }

        var report = await _reportService.GetAppointmentsReportAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(report);
    }

    [HttpGet("revenue")]
    public async Task<IActionResult> GetRevenueReport(
        [FromQuery] ReportFilterRequest filter,
        [FromQuery] string? format,
        CancellationToken cancellationToken)
    {
        if (IsPdfFormat(format))
        {
            var pdf = await _reportService.GenerateRevenuePdfAsync(filter, GetCurrentUser(), cancellationToken);
            return File(pdf, "application/pdf", $"revenue-report-{DateTime.UtcNow:yyyyMMddHHmmss}.pdf");
        }

        var report = await _reportService.GetRevenueReportAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(report);
    }

    [HttpGet("technician-performance")]
    public async Task<ActionResult<TechnicianPerformanceReportDto>> GetTechnicianPerformanceReport(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var report = await _reportService.GetTechnicianPerformanceReportAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(report);
    }

    [HttpGet("service-popularity")]
    public async Task<ActionResult<ServicePopularityReportDto>> GetServicePopularityReport(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var report = await _reportService.GetServicePopularityReportAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(report);
    }

    private static bool IsPdfFormat(string? format)
    {
        return string.Equals(format, "pdf", StringComparison.OrdinalIgnoreCase);
    }

    private CurrentUserContext GetCurrentUser()
    {
        var userIdClaim = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException("User id claim is missing.");

        return new CurrentUserContext
        {
            UserId = Guid.Parse(userIdClaim),
            Roles = User.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList()
        };
    }
}
