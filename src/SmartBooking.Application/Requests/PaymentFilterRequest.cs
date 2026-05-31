namespace SmartBooking.Application.Requests;

public class PaymentFilterRequest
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
