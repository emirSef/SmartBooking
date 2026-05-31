using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class TechnicianRepository : ITechnicianRepository
{
    private readonly ApplicationDbContext _context;

    public TechnicianRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<Technician?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        return await _context.Technicians
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.Id == id, cancellationToken);
    }

    public async Task<Technician?> GetByUserIdAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        return await _context.Technicians
            .Include(t => t.User)
            .FirstOrDefaultAsync(t => t.UserId == userId, cancellationToken);
    }

    public async Task<bool> OffersServiceAsync(Guid technicianId, Guid serviceId, CancellationToken cancellationToken = default)
    {
        return await _context.TechnicianServices
            .AnyAsync(ts => ts.TechnicianId == technicianId && ts.ServiceId == serviceId && ts.IsActive, cancellationToken);
    }

    public async Task<bool> IsAvailableForSlotAsync(Guid technicianId, DateTime startAt, DateTime endAt, CancellationToken cancellationToken = default)
    {
        var dayOfWeek = startAt.DayOfWeek;
        var startTime = TimeOnly.FromDateTime(startAt);
        var endTime = TimeOnly.FromDateTime(endAt);

        return await _context.TechnicianAvailabilities
            .AnyAsync(ta =>
                ta.TechnicianId == technicianId &&
                ta.DayOfWeek == dayOfWeek &&
                ta.IsAvailable &&
                ta.StartTime <= startTime &&
                ta.EndTime >= endTime,
                cancellationToken);
    }

    public async Task<IReadOnlyList<Technician>> GetActiveTechniciansAsync(CancellationToken cancellationToken = default)
    {
        return await _context.Technicians
            .Include(t => t.User)
            .Where(t => t.IsActive && t.User.IsActive)
            .OrderBy(t => t.User.FirstName)
            .ThenBy(t => t.User.LastName)
            .ToListAsync(cancellationToken);
    }
}
