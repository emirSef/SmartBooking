using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AppointmentsController : ControllerBase
{
    private readonly IAppointmentService _appointmentService;

    public AppointmentsController(IAppointmentService appointmentService)
    {
        _appointmentService = appointmentService;
    }

    /// <summary>Returns paginated appointments scoped by user role.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<AppointmentDto>>> GetAll(
        [FromQuery] AppointmentFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _appointmentService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns appointment details by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<AppointmentDetailsDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.GetByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (appointment is null)
        {
            return NotFound();
        }

        return Ok(appointment);
    }

    /// <summary>Creates an appointment. Customers create for themselves; admins may specify a customer.</summary>
    [HttpPost]
    public async Task<ActionResult<AppointmentDetailsDto>> Create(
        [FromBody] CreateAppointmentRequest request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.CreateAsync(request, GetCurrentUser(), cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = appointment.Id }, appointment);
    }

    /// <summary>Admin reschedule or assign technician.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<AppointmentDetailsDto>> Update(
        Guid id,
        [FromBody] UpdateAppointmentRequest request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.UpdateAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Admin confirms a pending appointment.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/confirm")]
    public async Task<ActionResult<AppointmentDetailsDto>> Confirm(
        Guid id,
        [FromBody] AssignTechnicianRequest? request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.ConfirmAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Admin assigns or changes the technician on a non-terminal appointment.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/assign-technician")]
    public async Task<ActionResult<AppointmentDetailsDto>> AssignTechnician(
        Guid id,
        [FromBody] AssignTechnicianRequest request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.AssignTechnicianAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Admin assigns or changes the technician on a non-terminal appointment.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPut("{id:guid}/technician")]
    public async Task<ActionResult<AppointmentDetailsDto>> ChangeTechnician(
        Guid id,
        [FromBody] AssignTechnicianRequest request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.AssignTechnicianAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Technician starts an assigned confirmed appointment.</summary>
    [Authorize(Roles = "Technician")]
    [HttpPost("{id:guid}/start")]
    public async Task<ActionResult<AppointmentDetailsDto>> Start(Guid id, CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.StartAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Technician completes an in-progress appointment.</summary>
    [Authorize(Roles = "Technician")]
    [HttpPost("{id:guid}/complete")]
    public async Task<ActionResult<AppointmentDetailsDto>> Complete(Guid id, CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.CompleteAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
    }

    /// <summary>Cancels an appointment according to role-based rules.</summary>
    [HttpPost("{id:guid}/cancel")]
    public async Task<ActionResult<AppointmentDetailsDto>> Cancel(
        Guid id,
        [FromBody] CancelAppointmentRequest request,
        CancellationToken cancellationToken)
    {
        var appointment = await _appointmentService.CancelAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(appointment);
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
