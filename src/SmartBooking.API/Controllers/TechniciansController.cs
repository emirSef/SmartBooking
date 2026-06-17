using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/technicians")]
[Authorize(Roles = "Admin")]
public class TechniciansController : ControllerBase
{
    private readonly ITechnicianService _technicianService;

    public TechniciansController(ITechnicianService technicianService)
    {
        _technicianService = technicianService;
    }

    /// <summary>Returns paginated technicians with services and availability summary.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<TechnicianDto>>> GetAll(
        [FromQuery] TechnicianFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _technicianService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns technician details including services and availability schedule.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<TechnicianDetailsDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var technician = await _technicianService.GetByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (technician is null)
        {
            return NotFound();
        }

        return Ok(technician);
    }

    /// <summary>Creates a technician user with services and weekly availability.</summary>
    [HttpPost]
    public async Task<ActionResult<TechnicianDetailsDto>> Create(
        [FromBody] CreateTechnicianRequest request,
        CancellationToken cancellationToken)
    {
        var technician = await _technicianService.CreateAsync(request, GetCurrentUser(), cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = technician.Id }, technician);
    }

    /// <summary>Updates technician profile and linked user account.</summary>
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<TechnicianDetailsDto>> Update(
        Guid id,
        [FromBody] UpdateTechnicianRequest request,
        CancellationToken cancellationToken)
    {
        var technician = await _technicianService.UpdateAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(technician);
    }

    /// <summary>Replaces the services a technician can perform.</summary>
    [HttpPost("{id:guid}/services")]
    public async Task<ActionResult<TechnicianDetailsDto>> UpdateServices(
        Guid id,
        [FromBody] UpdateTechnicianServicesRequest request,
        CancellationToken cancellationToken)
    {
        var technician = await _technicianService.UpdateServicesAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(technician);
    }

    /// <summary>Replaces the technician weekly availability schedule.</summary>
    [HttpPost("{id:guid}/availability")]
    public async Task<ActionResult<TechnicianDetailsDto>> UpdateAvailability(
        Guid id,
        [FromBody] UpdateTechnicianAvailabilityRequest request,
        CancellationToken cancellationToken)
    {
        var technician = await _technicianService.UpdateAvailabilityAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(technician);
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
