using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class ReviewRepository : Repository<Review>, IReviewRepository
{
    public ReviewRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<Review?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(r => r.User)
            .Include(r => r.Service)
            .Include(r => r.Appointment)
            .FirstOrDefaultAsync(r => r.Id == id, cancellationToken);
    }

    public override async Task<Review?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await GetDetailsByIdAsync(id, cancellationToken);
    }

    public async Task<Review?> GetByAppointmentIdAsync(Guid appointmentId, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(r => r.User)
            .Include(r => r.Service)
            .Include(r => r.Appointment)
            .FirstOrDefaultAsync(r => r.AppointmentId == appointmentId, cancellationToken);
    }

    public async Task<(IReadOnlyList<Review> Items, int TotalCount)> GetPagedAsync(
        ReviewQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet
            .Include(r => r.User)
            .Include(r => r.Service)
            .AsQueryable();

        if (filter.ServiceId.HasValue)
        {
            query = query.Where(r => r.ServiceId == filter.ServiceId.Value);
        }

        if (filter.UserId.HasValue)
        {
            query = query.Where(r => r.UserId == filter.UserId.Value);
        }

        if (filter.Rating.HasValue)
        {
            query = query.Where(r => r.Rating == filter.Rating.Value);
        }

        if (filter.IsApproved.HasValue)
        {
            query = query.Where(r => r.IsApproved == filter.IsApproved.Value);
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

    public async Task<ServiceRatingSummary?> GetApprovedRatingSummaryAsync(
        Guid serviceId,
        CancellationToken cancellationToken = default)
    {
        var ratings = await DbSet
            .Where(r => r.ServiceId == serviceId && r.IsApproved)
            .Select(r => r.Rating)
            .ToListAsync(cancellationToken);

        if (ratings.Count == 0)
        {
            return null;
        }

        return new ServiceRatingSummary
        {
            AverageRating = Math.Round(ratings.Average(), 2),
            ReviewCount = ratings.Count
        };
    }

    public async Task<IReadOnlyDictionary<Guid, ServiceRatingSummary>> GetApprovedRatingsByServiceIdsAsync(
        IEnumerable<Guid> serviceIds,
        CancellationToken cancellationToken = default)
    {
        var ids = serviceIds.Distinct().ToList();
        if (ids.Count == 0)
        {
            return new Dictionary<Guid, ServiceRatingSummary>();
        }

        var grouped = await DbSet
            .Where(r => ids.Contains(r.ServiceId) && r.IsApproved)
            .GroupBy(r => r.ServiceId)
            .Select(g => new
            {
                ServiceId = g.Key,
                AverageRating = g.Average(r => r.Rating),
                ReviewCount = g.Count()
            })
            .ToListAsync(cancellationToken);

        return grouped.ToDictionary(
            x => x.ServiceId,
            x => new ServiceRatingSummary
            {
                AverageRating = Math.Round(x.AverageRating, 2),
                ReviewCount = x.ReviewCount
            });
    }
}
