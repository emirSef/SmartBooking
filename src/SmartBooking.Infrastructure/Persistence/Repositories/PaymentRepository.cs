using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class PaymentRepository : Repository<Payment>, IPaymentRepository
{
    public PaymentRepository(ApplicationDbContext context)
        : base(context)
    {
    }

    public async Task<Payment?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.PaymentMethod)
            .Include(p => p.PaymentStatus)
            .FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
    }

    public override async Task<Payment?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await GetDetailsByIdAsync(id, cancellationToken);
    }

    public async Task<Payment?> GetByAppointmentIdAsync(Guid appointmentId, CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.PaymentMethod)
            .Include(p => p.PaymentStatus)
            .Where(p => p.AppointmentId == appointmentId)
            .OrderByDescending(p => p.CreatedAt)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Payment>> GetAllByAppointmentIdAsync(
        Guid appointmentId,
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.PaymentMethod)
            .Include(p => p.PaymentStatus)
            .Where(p => p.AppointmentId == appointmentId)
            .OrderByDescending(p => p.CreatedAt)
            .ToListAsync(cancellationToken);
    }

    public async Task<Payment?> GetByTransactionReferenceAsync(
        string transactionReference,
        CancellationToken cancellationToken = default)
    {
        return await DbSet
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.PaymentMethod)
            .Include(p => p.PaymentStatus)
            .FirstOrDefaultAsync(p => p.TransactionReference == transactionReference, cancellationToken);
    }

    public async Task<(IReadOnlyList<Payment> Items, int TotalCount)> GetPagedAsync(
        PaymentQueryFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = DbSet
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.PaymentMethod)
            .Include(p => p.PaymentStatus)
            .AsQueryable();

        if (filter.AppointmentId.HasValue)
        {
            query = query.Where(p => p.AppointmentId == filter.AppointmentId.Value);
        }

        if (filter.CustomerId.HasValue)
        {
            query = query.Where(p => p.Appointment.CustomerId == filter.CustomerId.Value);
        }

        if (filter.PaymentStatusId.HasValue)
        {
            query = query.Where(p => p.PaymentStatusId == filter.PaymentStatusId.Value);
        }

        if (filter.PaymentMethodId.HasValue)
        {
            query = query.Where(p => p.PaymentMethodId == filter.PaymentMethodId.Value);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(p => p.CreatedAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(p => p.CreatedAt <= filter.DateTo.Value);
        }

        var totalCount = await query.CountAsync(cancellationToken);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var items = await query
            .OrderByDescending(p => p.CreatedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return (items, totalCount);
    }
}
