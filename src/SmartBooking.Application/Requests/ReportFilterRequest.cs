namespace SmartBooking.Application.Requests;

public class ReportFilterRequest
{
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public Guid? ServiceId { get; set; }
    public Guid? TechnicianId { get; set; }
    public int? StatusId { get; set; }
    public int? PaymentStatusId { get; set; }
}
