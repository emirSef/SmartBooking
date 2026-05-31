namespace SmartBooking.Application.Requests;

public class ReviewFilterRequest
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
