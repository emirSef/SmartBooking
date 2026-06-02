using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class SearchHistoryService : ISearchHistoryService
{
    private readonly ISearchHistoryRepository _searchHistoryRepository;
    private readonly IUserRepository _userRepository;

    public SearchHistoryService(
        ISearchHistoryRepository searchHistoryRepository,
        IUserRepository userRepository)
    {
        _searchHistoryRepository = searchHistoryRepository;
        _userRepository = userRepository;
    }

    public async Task RecordQueryAsync(
        Guid userId,
        RecordSearchHistoryRequest request,
        CancellationToken cancellationToken = default)
    {
        var query = request.Query.Trim();
        if (query.Length < 2)
        {
            throw new ValidationException("Search query must be at least 2 characters.");
        }

        var user = await _userRepository.GetByIdAsync(userId, cancellationToken);
        if (user is null)
        {
            throw new NotFoundException("User not found.");
        }

        await _searchHistoryRepository.AddQueryAsync(userId, query, cancellationToken);
    }
}
