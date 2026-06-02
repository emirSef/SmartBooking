using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class CountryRepository : ICountryRepository
{
    private readonly ApplicationDbContext _context;

    public CountryRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<IReadOnlyList<Country>> GetActiveAsync(CancellationToken cancellationToken = default)
    {
        return await _context.Countries
            .Where(c => c.IsActive)
            .OrderBy(c => c.Name)
            .ToListAsync(cancellationToken);
    }

    public async Task<Country?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await _context.Countries.FindAsync([id], cancellationToken);
    }
}
