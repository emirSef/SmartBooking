using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class PaymentQueryFilter
{
    public Guid? AppointmentId { get; set; }
    public Guid? CustomerId { get; set; }
    public int? PaymentStatusId { get; set; }
    public int? PaymentMethodId { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface IPaymentRepository : IRepository<Payment>
{
    Task<Payment?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<Payment?> GetByAppointmentIdAsync(Guid appointmentId, CancellationToken cancellationToken = default);

    Task<Payment?> GetByTransactionReferenceAsync(
        string transactionReference,
        CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<Payment> Items, int TotalCount)> GetPagedAsync(
        PaymentQueryFilter filter,
        CancellationToken cancellationToken = default);
}
