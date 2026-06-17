using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Common;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class SystemLookupRepository : ISystemLookupRepository
{
    private readonly ApplicationDbContext _dbContext;

    public SystemLookupRepository(ApplicationDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<IReadOnlyList<LookupEntity>> GetAppointmentStatusesAsync(CancellationToken cancellationToken = default)
        => await _dbContext.AppointmentStatuses.AsNoTracking().OrderBy(s => s.Id).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<LookupEntity>> GetPaymentStatusesAsync(CancellationToken cancellationToken = default)
        => await _dbContext.PaymentStatuses.AsNoTracking().OrderBy(s => s.Id).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<LookupEntity>> GetPaymentMethodsAsync(CancellationToken cancellationToken = default)
        => await _dbContext.PaymentMethods.AsNoTracking().OrderBy(s => s.Id).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<LookupEntity>> GetRolesAsync(CancellationToken cancellationToken = default)
        => await _dbContext.Roles.AsNoTracking().OrderBy(s => s.Id).ToListAsync(cancellationToken);
}
