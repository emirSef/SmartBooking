using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/service-categories")]
[Authorize]
public class ServiceCategoriesController : ControllerBase
{
    private readonly IServiceCategoryService _serviceCategoryService;

    public ServiceCategoriesController(IServiceCategoryService serviceCategoryService)
    {
        _serviceCategoryService = serviceCategoryService;
    }

    /// <summary>Returns paginated service categories with optional search and active filter.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<ServiceCategoryDto>>> GetAll(
        [FromQuery] string? search,
        [FromQuery] bool? isActive,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10,
        CancellationToken cancellationToken = default)
    {
        var result = await _serviceCategoryService.GetPagedAsync(search, isActive, page, pageSize, cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns a service category by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<ServiceCategoryDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var category = await _serviceCategoryService.GetByIdAsync(id, cancellationToken);
        if (category is null)
        {
            return NotFound();
        }

        return Ok(category);
    }

    /// <summary>Creates a new service category. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost]
    public async Task<ActionResult<ServiceCategoryDto>> Create(
        [FromBody] CreateServiceCategoryRequest request,
        CancellationToken cancellationToken)
    {
        var category = await _serviceCategoryService.CreateAsync(request, cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = category.Id }, category);
    }

    /// <summary>Updates a service category. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPut("{id:guid}")]
    public async Task<ActionResult<ServiceCategoryDto>> Update(
        Guid id,
        [FromBody] UpdateServiceCategoryRequest request,
        CancellationToken cancellationToken)
    {
        var category = await _serviceCategoryService.UpdateAsync(id, request, cancellationToken);
        if (category is null)
        {
            return NotFound();
        }

        return Ok(category);
    }

    /// <summary>Deletes or deactivates a service category. Admin only.</summary>
    [Authorize(Roles = "Admin")]
    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, CancellationToken cancellationToken)
    {
        var result = await _serviceCategoryService.DeleteAsync(id, cancellationToken);
        if (result is null)
        {
            return NotFound();
        }

        if (result.Deactivated)
        {
            return Ok(new
            {
                message = "Category has linked services and was deactivated instead of deleted.",
                category = result.Category
            });
        }

        return NoContent();
    }
}
