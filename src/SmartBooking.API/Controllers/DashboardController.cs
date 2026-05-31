using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/dashboard")]
[Authorize(Roles = "Admin")]
public class DashboardController : ControllerBase
{
    private readonly IDashboardService _dashboardService;

    public DashboardController(IDashboardService dashboardService)
    {
        _dashboardService = dashboardService;
    }

    [HttpGet("summary")]
    public async Task<ActionResult<DashboardSummaryDto>> GetSummary(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _dashboardService.GetSummaryAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    [HttpGet("appointments-by-day")]
    public async Task<ActionResult<IReadOnlyList<AppointmentsByDayDto>>> GetAppointmentsByDay(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _dashboardService.GetAppointmentsByDayAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    [HttpGet("revenue-by-service")]
    public async Task<ActionResult<IReadOnlyList<RevenueByServiceDto>>> GetRevenueByService(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _dashboardService.GetRevenueByServiceAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    [HttpGet("top-services")]
    public async Task<ActionResult<IReadOnlyList<TopServiceDto>>> GetTopServices(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _dashboardService.GetTopServicesAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    [HttpGet("technician-performance")]
    public async Task<ActionResult<IReadOnlyList<TechnicianPerformanceDto>>> GetTechnicianPerformance(
        [FromQuery] ReportFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _dashboardService.GetTechnicianPerformanceAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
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
