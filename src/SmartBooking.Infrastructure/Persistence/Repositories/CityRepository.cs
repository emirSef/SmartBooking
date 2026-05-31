using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class CityRepository : ICityRepository
{
    private readonly ApplicationDbContext _context;

    public CityRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<bool> ExistsActiveAsync(Guid cityId, CancellationToken cancellationToken = default)
    {
        return await _context.Cities
            .AnyAsync(c => c.Id == cityId && c.IsActive, cancellationToken);
    }
}
