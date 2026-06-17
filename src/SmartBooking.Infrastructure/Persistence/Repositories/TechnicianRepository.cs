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



    public async Task<Technician?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default)

    {

        return await _context.Technicians

            .Include(t => t.User)

            .ThenInclude(u => u.City)

            .Include(t => t.TechnicianServices)

            .ThenInclude(ts => ts.Service)

            .Include(t => t.Availabilities)

            .FirstOrDefaultAsync(t => t.Id == id, cancellationToken);

    }



    public async Task<bool> OffersServiceAsync(Guid technicianId, Guid serviceId, CancellationToken cancellationToken = default)

    {

        return await _context.TechnicianServices

            .AnyAsync(ts => ts.TechnicianId == technicianId && ts.ServiceId == serviceId && ts.IsActive, cancellationToken);

    }



    public async Task<bool> IsAvailableForSlotAsync(Guid technicianId, DateTime startAt, DateTime endAt, CancellationToken cancellationToken = default)

    {

        var localStart = Core.Common.BusinessTime.ToBusinessTime(startAt);

        var localEnd = Core.Common.BusinessTime.ToBusinessTime(endAt);



        var dayOfWeek = localStart.DayOfWeek;

        var startTime = TimeOnly.FromDateTime(localStart);

        var endTime = TimeOnly.FromDateTime(localEnd);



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



    public async Task<IReadOnlyList<Technician>> GetActiveTechniciansForServiceAsync(

        Guid serviceId,

        CancellationToken cancellationToken = default)

    {

        return await _context.Technicians

            .AsNoTracking()

            .Include(t => t.User)

            .Where(t =>

                t.IsActive &&

                t.User.IsActive &&

                t.TechnicianServices.Any(ts => ts.ServiceId == serviceId && ts.IsActive))

            .OrderBy(t => t.User.FirstName)

            .ThenBy(t => t.User.LastName)

            .ToListAsync(cancellationToken);

    }



    public async Task<IReadOnlyList<TechnicianAvailability>> GetAvailabilitiesForDayAsync(

        IReadOnlyCollection<Guid> technicianIds,

        DayOfWeek dayOfWeek,

        CancellationToken cancellationToken = default)

    {

        return await _context.TechnicianAvailabilities

            .Where(ta =>

                technicianIds.Contains(ta.TechnicianId) &&

                ta.DayOfWeek == dayOfWeek &&

                ta.IsAvailable)

            .ToListAsync(cancellationToken);

    }



    public async Task<(IReadOnlyList<Technician> Items, int TotalCount)> GetPagedAsync(

        TechnicianQueryFilter filter,

        CancellationToken cancellationToken = default)

    {

        var query = _context.Technicians

            .Include(t => t.User)

            .ThenInclude(u => u.City)

            .Include(t => t.TechnicianServices)

            .ThenInclude(ts => ts.Service)

            .Include(t => t.Availabilities)

            .AsQueryable();



        if (!string.IsNullOrWhiteSpace(filter.Search))

        {

            query = query.Where(t =>

                t.User.FirstName.Contains(filter.Search) ||

                t.User.LastName.Contains(filter.Search) ||

                t.User.Email.Contains(filter.Search));

        }



        if (filter.IsActive.HasValue)

        {

            query = query.Where(t => t.IsActive == filter.IsActive.Value && t.User.IsActive == filter.IsActive.Value);

        }



        var totalCount = await query.CountAsync(cancellationToken);

        var page = Math.Max(filter.Page, 1);

        var pageSize = Math.Clamp(filter.PageSize, 1, 100);



        var items = await query

            .OrderBy(t => t.User.FirstName)

            .ThenBy(t => t.User.LastName)

            .Skip((page - 1) * pageSize)

            .Take(pageSize)

            .ToListAsync(cancellationToken);



        return (items, totalCount);

    }



    public async Task AddAsync(Technician technician, CancellationToken cancellationToken = default)
    {
        await _context.Technicians.AddAsync(technician, cancellationToken);
    }

    public async Task AddServicesAsync(
        Guid technicianId,
        IEnumerable<Guid> serviceIds,
        CancellationToken cancellationToken = default)
    {
        foreach (var serviceId in serviceIds.Distinct())
        {
            await _context.TechnicianServices.AddAsync(
                new Core.Entities.TechnicianService
                {
                    TechnicianId = technicianId,
                    ServiceId = serviceId,
                    IsActive = true
                },
                cancellationToken);
        }
    }

    public async Task AddAvailabilitiesAsync(
        Guid technicianId,
        IEnumerable<TechnicianAvailability> availabilities,
        CancellationToken cancellationToken = default)
    {
        await _context.TechnicianAvailabilities.AddRangeAsync(availabilities, cancellationToken);
    }

    public void Update(Technician technician)

    {

        _context.Technicians.Update(technician);

    }



    public async Task ReplaceServicesAsync(

        Guid technicianId,

        IEnumerable<Guid> serviceIds,

        CancellationToken cancellationToken = default)

    {

        var existing = await _context.TechnicianServices

            .Where(ts => ts.TechnicianId == technicianId)

            .ToListAsync(cancellationToken);



        _context.TechnicianServices.RemoveRange(existing);



        foreach (var serviceId in serviceIds.Distinct())

        {

            await _context.TechnicianServices.AddAsync(
                new Core.Entities.TechnicianService
                {
                    TechnicianId = technicianId,
                    ServiceId = serviceId,
                    IsActive = true
                },
                cancellationToken);

        }

    }



    public async Task ReplaceAvailabilitiesAsync(

        Guid technicianId,

        IEnumerable<TechnicianAvailability> availabilities,

        CancellationToken cancellationToken = default)

    {

        var existing = await _context.TechnicianAvailabilities

            .Where(ta => ta.TechnicianId == technicianId)

            .ToListAsync(cancellationToken);



        _context.TechnicianAvailabilities.RemoveRange(existing);

        await _context.TechnicianAvailabilities.AddRangeAsync(availabilities, cancellationToken);

    }



    public Task SaveChangesAsync(CancellationToken cancellationToken = default)

    {

        return _context.SaveChangesAsync(cancellationToken);

    }

}


