using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/availability")]
[Authorize]
public class AvailabilityController : ControllerBase
{
    private readonly IAvailabilityService _availabilityService;

    public AvailabilityController(IAvailabilityService availabilityService)
    {
        _availabilityService = availabilityService;
    }

    /// <summary>
    /// Returns real free slots for a service on a business-local date,
    /// based on technician availability and existing appointments.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<ServiceAvailabilityDto>> GetAvailability(
        [FromQuery] Guid serviceId,
        [FromQuery] DateOnly date,
        CancellationToken cancellationToken)
    {
        if (serviceId == Guid.Empty)
        {
            return BadRequest(new { message = "serviceId is required." });
        }

        var result = await _availabilityService.GetAvailableSlotsAsync(serviceId, date, cancellationToken);
        return Ok(result);
    }
}
