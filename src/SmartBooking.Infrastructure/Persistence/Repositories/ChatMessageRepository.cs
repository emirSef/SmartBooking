using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class ChatMessageRepository : Repository<ChatMessage>, IChatMessageRepository
{
    public ChatMessageRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<IReadOnlyList<ChatMessage>> GetBySessionIdAsync(
        Guid chatSessionId,
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Where(m => m.ChatSessionId == chatSessionId)
            .OrderBy(m => m.CreatedAt)
            .ToListAsync(cancellationToken);
    }

    public async Task<(IReadOnlyList<ChatMessage> Items, int TotalCount)> GetPagedBySessionIdAsync(
        Guid chatSessionId,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet.Where(m => m.ChatSessionId == chatSessionId);

        var totalCount = await query.CountAsync(cancellationToken);

        var items = await query
            .OrderBy(m => m.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }
}
