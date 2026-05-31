using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class NotificationRepository : Repository<Notification>, INotificationRepository
{
    public NotificationRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<Notification?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(n => n.User)
            .FirstOrDefaultAsync(n => n.Id == id, cancellationToken);
    }

    public override async Task<Notification?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await GetDetailsByIdAsync(id, cancellationToken);
    }

    public async Task<(IReadOnlyList<Notification> Items, int TotalCount)> GetPagedAsync(
        NotificationQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet.AsQueryable();

        if (filter.UserId.HasValue)
        {
            query = query.Where(n => n.UserId == filter.UserId.Value);
        }

        if (filter.IsRead.HasValue)
        {
            query = query.Where(n => n.IsRead == filter.IsRead.Value);
        }

        if (!string.IsNullOrWhiteSpace(filter.NotificationType))
        {
            query = query.Where(n => n.NotificationType == filter.NotificationType);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(n => n.CreatedAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(n => n.CreatedAt <= filter.DateTo.Value);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var items = await query
            .OrderByDescending(n => n.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }

    public async Task<int> MarkAllAsReadAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        var unread = await DbSet
            .Where(n => n.UserId == userId && !n.IsRead)
            .ToListAsync(cancellationToken);

        if (unread.Count == 0)
        {
            return 0;
        }

        var now = DateTime.UtcNow;
        foreach (var notification in unread)
        {
            notification.IsRead = true;
            notification.ReadAt = now;
            notification.UpdatedAt = now;
        }

        await Context.SaveChangesAsync(cancellationToken);
        return unread.Count;
    }
}
