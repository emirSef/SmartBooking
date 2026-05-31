using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class SearchHistoryRepository : ISearchHistoryRepository
{
    private readonly ApplicationDbContext _context;

    public SearchHistoryRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<string>> GetRecentQueriesByUserIdAsync(
        Guid userId,
        int take = 20,
        CancellationToken cancellationToken = default)
    {
        return await _context.SearchHistories
            .Where(s => s.UserId == userId)
            .OrderByDescending(s => s.CreatedAt)
            .Select(s => s.SearchQuery)
            .Take(take)
            .ToListAsync(cancellationToken);
    }
}
