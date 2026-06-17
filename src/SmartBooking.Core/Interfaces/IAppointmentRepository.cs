using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class AppointmentQueryFilter
{
    public string? Search { get; set; }
    public Guid? ServiceId { get; set; }
    public Guid? TechnicianId { get; set; }
    public Guid? CustomerId { get; set; }
    public Guid? TechnicianUserId { get; set; }
    public int? StatusId { get; set; }
    public DateTime? DateFrom { get; set; }

    /// <summary>Exclusive UTC upper bound derived from the selected business calendar day.</summary>
    public DateTime? DateTo { get; set; }
    public int? PaymentStatusId { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface IAppointmentRepository : IRepository<Appointment>
{
    Task<Appointment?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<Appointment> Items, int TotalCount)> GetPagedAsync(
        AppointmentQueryFilter filter,
        CancellationToken cancellationToken = default);

    Task<bool> HasTechnicianOverlapAsync(
        Guid technicianId,
        DateTime startAt,
        DateTime endAt,
        Guid? excludeAppointmentId = null,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Appointment>> GetByCustomerIdAsync(
        Guid customerId,
        CancellationToken cancellationToken = default);

    Task<Dictionary<Guid, int>> GetCompletedAppointmentCountsByServiceAsync(
        CancellationToken cancellationToken = default);

    /// <summary>Non-cancelled appointments for the given technicians overlapping the UTC window.</summary>
    Task<IReadOnlyList<Appointment>> GetActiveAppointmentsForTechniciansAsync(
        IReadOnlyCollection<Guid> technicianIds,
        DateTime fromUtc,
        DateTime toUtc,
        CancellationToken cancellationToken = default);
}
