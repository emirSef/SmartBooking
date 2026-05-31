namespace SmartBooking.Application.Requests;

public class AppointmentFilterRequest
{
    public string? Search { get; set; }
    public Guid? ServiceId { get; set; }
    public Guid? TechnicianId { get; set; }
    public int? StatusId { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int? PaymentStatusId { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}
