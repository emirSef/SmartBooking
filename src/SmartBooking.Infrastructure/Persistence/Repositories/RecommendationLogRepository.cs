using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class RecommendationLogRepository : Repository<RecommendationLog>, IRecommendationLogRepository
{
    public RecommendationLogRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task AddRangeAsync(IEnumerable<RecommendationLog> logs, CancellationToken cancellationToken = default)
    {
        await DbSet.AddRangeAsync(logs, cancellationToken);
    }

    public async Task<(IReadOnlyList<RecommendationLog> Items, int TotalCount)> GetPagedAsync(
        RecommendationLogQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet
            .Include(r => r.User)
            .Include(r => r.Service!)
            .ThenInclude(s => s.ServiceCategory)
            .AsQueryable();

        if (filter.UserId.HasValue)
        {
            query = query.Where(r => r.UserId == filter.UserId.Value);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(r => r.CreatedAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(r => r.CreatedAt <= filter.DateTo.Value);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var items = await query
            .OrderByDescending(r => r.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }

    public async Task<IReadOnlyList<RecommendationLog>> GetLatestBatchForUserAsync(
        Guid userId,
        CancellationToken cancellationToken = default)
    {
        var latestCreatedAt = await DbSet
            .Where(r => r.UserId == userId)
            .OrderByDescending(r => r.CreatedAt)
            .Select(r => r.CreatedAt)
            .FirstOrDefaultAsync(cancellationToken);

        if (latestCreatedAt == default)
        {
            return Array.Empty<RecommendationLog>();
        }

        return await DbSet
            .Include(r => r.Service!)
            .ThenInclude(s => s.ServiceCategory)
            .Where(r => r.UserId == userId && r.CreatedAt == latestCreatedAt)
            .OrderByDescending(r => r.Score)
            .ToListAsync(cancellationToken);
    }
}
