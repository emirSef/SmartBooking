using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class ChatSessionRepository : Repository<ChatSession>, IChatSessionRepository
{
    public ChatSessionRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<ChatSession?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(cs => cs.User)
            .Include(cs => cs.Messages)
            .FirstOrDefaultAsync(cs => cs.Id == id, cancellationToken);
    }

    public override async Task<ChatSession?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await GetDetailsByIdAsync(id, cancellationToken);
    }

    public async Task<(IReadOnlyList<ChatSession> Items, int TotalCount)> GetPagedAsync(
        ChatSessionQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet
            .Include(cs => cs.User)
            .Include(cs => cs.Messages)
            .AsQueryable();

        if (filter.UserId.HasValue)
        {
            query = query.Where(cs => cs.UserId == filter.UserId.Value);
        }

        if (filter.IsActive.HasValue)
        {
            query = query.Where(cs => cs.IsActive == filter.IsActive.Value);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(cs => cs.StartedAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(cs => cs.StartedAt <= filter.DateTo.Value);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var items = await query
            .OrderByDescending(cs => cs.StartedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }
}
