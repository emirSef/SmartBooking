using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/services")]
[Authorize]
public class ServicesController : ControllerBase
{
    private readonly IServiceCatalogService _serviceCatalogService;

    public ServicesController(IServiceCatalogService serviceCatalogService)
    {
        _serviceCatalogService = serviceCatalogService;
    }

    /// <summary>Returns paginated services with optional search, category, price, and active filters.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<ServiceDto>>> GetAll(
        [FromQuery] string? search,
        [FromQuery] Guid? categoryId,
        [FromQuery] decimal? minPrice,
        [FromQuery] decimal? maxPrice,
        [FromQuery] bool? isActive,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        CancellationToken cancellationToken = default)
    {
        var result = await _serviceCatalogService.GetPagedAsync(
            search, categoryId, minPrice, maxPrice, isActive, page, pageSize, cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns a service by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<ServiceDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var service = await _serviceCatalogService.GetByIdAsync(id, cancellationToken);
        if (service is null)
        {
            return NotFound();
        }

        return Ok(service);
    }

    /// <summary>Creates a new service. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost]
    public async Task<ActionResult<ServiceDto>> Create(
        [FromBody] CreateServiceRequest request,
        CancellationToken cancellationToken)
    {
        var service = await _serviceCatalogService.CreateAsync(request, cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = service.Id }, service);
    }

    /// <summary>Updates a service. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<ServiceDto>> Update(
        Guid id,
        [FromBody] UpdateServiceRequest request,
        CancellationToken cancellationToken)
    {
        var service = await _serviceCatalogService.UpdateAsync(id, request, cancellationToken);
        if (service is null)
        {
            return NotFound();
        }

        return Ok(service);
    }

    /// <summary>Deletes or deactivates a service. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, CancellationToken cancellationToken)
    {
        var result = await _serviceCatalogService.DeleteAsync(id, cancellationToken);
        if (result is null)
        {
            return NotFound();
        }

        if (result.Deactivated)
        {
            return Ok(new
            {
                message = "Service has linked appointments and was deactivated instead of deleted.",
                service = result.Service
            });
        }

        return NoContent();
    }
}
