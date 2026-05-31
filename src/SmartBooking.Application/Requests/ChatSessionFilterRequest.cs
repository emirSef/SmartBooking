namespace SmartBooking.Application.Requests;

public class ChatSessionFilterRequest
{
    public Guid? UserId { get; set; }
    public bool? IsActive { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}
