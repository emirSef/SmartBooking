namespace SmartBooking.Application.Requests;

public class NotificationFilterRequest
{
    public bool? IsRead { get; set; }
    public string? NotificationType { get; set; }
    public Guid? UserId { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}
