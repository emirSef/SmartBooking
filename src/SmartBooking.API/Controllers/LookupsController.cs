using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/lookups")]
[Authorize(Roles = "Admin")]
public class LookupsController : ControllerBase
{
    private readonly ILookupService _lookupService;

    public LookupsController(ILookupService lookupService)
    {
        _lookupService = lookupService;
    }

    [HttpGet("customers")]
    public async Task<ActionResult<IReadOnlyList<LookupItemDto>>> GetCustomers(CancellationToken cancellationToken)
    {
        var customers = await _lookupService.GetCustomersAsync(cancellationToken);
        return Ok(customers);
    }

    [HttpGet("technicians")]
    public async Task<ActionResult<IReadOnlyList<LookupItemDto>>> GetTechnicians(CancellationToken cancellationToken)
    {
        var technicians = await _lookupService.GetTechniciansAsync(cancellationToken);
        return Ok(technicians);
    }

    /// <summary>
    /// Active cities for dropdowns. Anonymous because registration needs it
    /// before the user has an account.
    /// </summary>
    [AllowAnonymous]
    [HttpGet("cities")]
    public async Task<ActionResult<IReadOnlyList<LookupItemDto>>> GetCities(CancellationToken cancellationToken)
    {
        var cities = await _lookupService.GetCitiesAsync(cancellationToken);
        return Ok(cities);
    }

    /// <summary>
    /// Read-only system lookups (statuses, payment methods, roles).
    /// These drive business rules and are not editable through the admin UI.
    /// </summary>
    [HttpGet("system")]
    public async Task<ActionResult<SystemLookupsDto>> GetSystemLookups(CancellationToken cancellationToken)
    {
        var lookups = await _lookupService.GetSystemLookupsAsync(cancellationToken);
        return Ok(lookups);
    }
}
