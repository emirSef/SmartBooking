using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class AppointmentRepository : Repository<Appointment>, IAppointmentRepository
{
    public AppointmentRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<Appointment?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(a => a.Customer)
            .Include(a => a.Service)
            .Include(a => a.Technician!)
            .ThenInclude(t => t.User)
            .Include(a => a.AppointmentStatus)
            .Include(a => a.Payments)
            .ThenInclude(p => p.PaymentStatus)
            .Include(a => a.Payments)
            .ThenInclude(p => p.PaymentMethod)
            .FirstOrDefaultAsync(a => a.Id == id, cancellationToken);
    }

    public override async Task<Appointment?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await GetDetailsByIdAsync(id, cancellationToken);
    }

    public async Task<(IReadOnlyList<Appointment> Items, int TotalCount)> GetPagedAsync(
        AppointmentQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet
            .Include(a => a.Customer)
            .Include(a => a.Service)
            .Include(a => a.Technician!)
            .ThenInclude(t => t.User)
            .Include(a => a.AppointmentStatus)
            .Include(a => a.Payments)
            .ThenInclude(p => p.PaymentStatus)
            .Include(a => a.Payments)
            .ThenInclude(p => p.PaymentMethod)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(filter.Search))
        {
            query = query.Where(a =>
                a.Customer.FirstName.Contains(filter.Search) ||
                a.Customer.LastName.Contains(filter.Search) ||
                a.Customer.Email.Contains(filter.Search));
        }

        if (filter.ServiceId.HasValue)
        {
            query = query.Where(a => a.ServiceId == filter.ServiceId.Value);
        }

        if (filter.TechnicianId.HasValue)
        {
            query = query.Where(a => a.TechnicianId == filter.TechnicianId.Value);
        }

        if (filter.CustomerId.HasValue)
        {
            query = query.Where(a => a.CustomerId == filter.CustomerId.Value);
        }

        if (filter.TechnicianUserId.HasValue)
        {
            query = query.Where(a => a.Technician != null && a.Technician.UserId == filter.TechnicianUserId.Value);
        }

        if (filter.StatusId.HasValue)
        {
            query = query.Where(a => a.AppointmentStatusId == filter.StatusId.Value);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(a => a.StartAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            // DateTo is the exclusive UTC upper bound for the selected business calendar day(s).
            query = query.Where(a => a.StartAt < filter.DateTo.Value);
        }

        if (filter.PaymentStatusId.HasValue)
        {
            // Filter by the status of the latest (active) payment attempt.
            query = query.Where(a => a.Payments
                .OrderByDescending(p => p.CreatedAt)
                .Select(p => (int?)p.PaymentStatusId)
                .FirstOrDefault() == filter.PaymentStatusId.Value);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var items = await query
            .OrderByDescending(a => a.StartAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }

    public async Task<bool> HasTechnicianOverlapAsync(
        Guid technicianId,
        DateTime startAt,
        DateTime endAt,
        Guid? excludeAppointmentId = null,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet.Where(a =>
            a.TechnicianId == technicianId &&
            a.AppointmentStatusId != 5 &&
            a.StartAt < endAt &&
            startAt < a.EndAt);

        if (excludeAppointmentId.HasValue)
        {
            query = query.Where(a => a.Id != excludeAppointmentId.Value);
        }

        return await query.AnyAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Appointment>> GetByCustomerIdAsync(
        Guid customerId,
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(a => a.Service)
            .ThenInclude(s => s.ServiceCategory)
            .Where(a => a.CustomerId == customerId && a.AppointmentStatusId != 5)
            .ToListAsync(cancellationToken);
    }

    public async Task<Dictionary<Guid, int>> GetCompletedAppointmentCountsByServiceAsync(
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Where(a => a.AppointmentStatusId == 4)
            .GroupBy(a => a.ServiceId)
            .Select(g => new { ServiceId = g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.ServiceId, x => x.Count, cancellationToken);
    }

    public async Task<IReadOnlyList<Appointment>> GetActiveAppointmentsForTechniciansAsync(
        IReadOnlyCollection<Guid> technicianIds,
        DateTime fromUtc,
        DateTime toUtc,
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Where(a =>
                a.TechnicianId.HasValue &&
                technicianIds.Contains(a.TechnicianId.Value) &&
                a.AppointmentStatusId != 5 &&
                a.StartAt < toUtc &&
                fromUtc < a.EndAt)
            .ToListAsync(cancellationToken);
    }
}
