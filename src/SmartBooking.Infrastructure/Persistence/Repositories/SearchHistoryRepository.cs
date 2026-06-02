using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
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

    public async Task AddQueryAsync(
        Guid userId,
        string query,
        CancellationToken cancellationToken = default)
    {
        var normalized = query.Trim();
        if (normalized.Length < 2)
        {
            return;
        }

        var duplicateExists = await _context.SearchHistories
            .AnyAsync(
                s => s.UserId == userId &&
                     s.SearchQuery.ToLower() == normalized.ToLower(),
                cancellationToken);

        if (duplicateExists)
        {
            return;
        }

        await _context.SearchHistories.AddAsync(
            new SearchHistory
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                SearchQuery = normalized,
                CreatedAt = DateTime.UtcNow,
            },
            cancellationToken);

        await _context.SaveChangesAsync(cancellationToken);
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
