using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class ServiceRatingSummary
{
    public double AverageRating { get; set; }
    public int ReviewCount { get; set; }
}

public class ReviewQueryFilter
{
    public Guid? ServiceId { get; set; }
    public Guid? UserId { get; set; }
    public int? Rating { get; set; }
    public bool? IsApproved { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface IReviewRepository : IRepository<Review>
{
    Task<Review?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<Review?> GetByAppointmentIdAsync(Guid appointmentId, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<Review> Items, int TotalCount)> GetPagedAsync(
        ReviewQueryFilter filter,
        CancellationToken cancellationToken = default);

    Task<ServiceRatingSummary?> GetApprovedRatingSummaryAsync(
        Guid serviceId,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<Guid, ServiceRatingSummary>> GetApprovedRatingsByServiceIdsAsync(
        IEnumerable<Guid> serviceIds,
        CancellationToken cancellationToken = default);
}
