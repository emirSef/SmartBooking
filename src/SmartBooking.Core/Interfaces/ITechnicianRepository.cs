using SmartBooking.Core.Entities;



namespace SmartBooking.Core.Interfaces;



public class TechnicianQueryFilter

{

    public string? Search { get; set; }

    public bool? IsActive { get; set; }

    public int Page { get; set; } = 1;

    public int PageSize { get; set; } = 10;

}



public interface ITechnicianRepository

{

    Task<Technician?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<Technician?> GetByUserIdAsync(Guid userId, CancellationToken cancellationToken = default);

    Task<Technician?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<bool> OffersServiceAsync(Guid technicianId, Guid serviceId, CancellationToken cancellationToken = default);

    Task<bool> IsAvailableForSlotAsync(Guid technicianId, DateTime startAt, DateTime endAt, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Technician>> GetActiveTechniciansAsync(CancellationToken cancellationToken = default);



    Task<IReadOnlyList<Technician>> GetActiveTechniciansForServiceAsync(

        Guid serviceId,

        CancellationToken cancellationToken = default);



    Task<IReadOnlyList<TechnicianAvailability>> GetAvailabilitiesForDayAsync(

        IReadOnlyCollection<Guid> technicianIds,

        DayOfWeek dayOfWeek,

        CancellationToken cancellationToken = default);



    Task<(IReadOnlyList<Technician> Items, int TotalCount)> GetPagedAsync(

        TechnicianQueryFilter filter,

        CancellationToken cancellationToken = default);



    Task AddAsync(Technician technician, CancellationToken cancellationToken = default);

    Task AddServicesAsync(Guid technicianId, IEnumerable<Guid> serviceIds, CancellationToken cancellationToken = default);

    Task AddAvailabilitiesAsync(
        Guid technicianId,
        IEnumerable<TechnicianAvailability> availabilities,
        CancellationToken cancellationToken = default);

    void Update(Technician technician);

    Task ReplaceServicesAsync(Guid technicianId, IEnumerable<Guid> serviceIds, CancellationToken cancellationToken = default);

    Task ReplaceAvailabilitiesAsync(

        Guid technicianId,

        IEnumerable<TechnicianAvailability> availabilities,

        CancellationToken cancellationToken = default);

    Task SaveChangesAsync(CancellationToken cancellationToken = default);

}


