using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/search-history")]
[Authorize(Roles = "Customer")]
public class SearchHistoryController : ControllerBase
{
    private readonly ISearchHistoryService _searchHistoryService;

    public SearchHistoryController(ISearchHistoryService searchHistoryService)
    {
        _searchHistoryService = searchHistoryService;
    }

    /// <summary>Records a customer service search query for recommendations.</summary>
    [HttpPost]
    public async Task<IActionResult> Record(
        [FromBody] RecordSearchHistoryRequest request,
        CancellationToken cancellationToken)
    {
        var userId = GetUserId();
        await _searchHistoryService.RecordQueryAsync(userId, request, cancellationToken);
        return NoContent();
    }

    private Guid GetUserId()
    {
        var claim = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException("User id claim is missing.");

        return Guid.Parse(claim);
    }
}
