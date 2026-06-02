using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/cities")]
[Authorize(Roles = "Admin")]
public class CitiesController : ControllerBase
{
    private readonly ICityService _cityService;

    public CitiesController(ICityService cityService)
    {
        _cityService = cityService;
    }

    [HttpGet]
    public async Task<ActionResult<PagedResult<CityDto>>> GetAll(
        [FromQuery] string? search,
        [FromQuery] bool? isActive,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var result = await _cityService.GetPagedAsync(search, isActive, page, pageSize, cancellationToken);
        return Ok(result);
    }

    [HttpGet("countries")]
    public async Task<ActionResult<IReadOnlyList<CountryDto>>> GetCountries(CancellationToken cancellationToken)
    {
        var countries = await _cityService.GetCountriesAsync(cancellationToken);
        return Ok(countries);
    }

    [HttpGet("{id:guid}")]
    public async Task<ActionResult<CityDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var city = await _cityService.GetByIdAsync(id, cancellationToken);
        if (city is null)
        {
            return NotFound();
        }

        return Ok(city);
    }

    [HttpPost]
    public async Task<ActionResult<CityDto>> Create(
        [FromBody] CreateCityRequest request,
        CancellationToken cancellationToken)
    {
        var city = await _cityService.CreateAsync(request, cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = city.Id }, city);
    }

    [HttpPut("{id:guid}")]
    public async Task<ActionResult<CityDto>> Update(
        Guid id,
        [FromBody] UpdateCityRequest request,
        CancellationToken cancellationToken)
    {
        var city = await _cityService.UpdateAsync(id, request, cancellationToken);
        if (city is null)
        {
            return NotFound();
        }

        return Ok(city);
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Delete(Guid id, CancellationToken cancellationToken)
    {
        var result = await _cityService.DeleteAsync(id, cancellationToken);
        if (result is null)
        {
            return NotFound();
        }

        if (result.Deactivated)
        {
            return Ok(new
            {
                message = "City has linked users and was deactivated instead of deleted.",
                city = result.City
            });
        }

        return NoContent();
    }
}
