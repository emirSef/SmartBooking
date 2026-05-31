namespace SmartBooking.Application.Messaging;

public class NotificationMessage
{
    public Guid UserId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string NotificationType { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
    public Guid? RelatedEntityId { get; set; }
}

public class AppointmentCreatedMessage : NotificationMessage;

public class AppointmentConfirmedMessage : NotificationMessage;

public class AppointmentCancelledMessage : NotificationMessage;

public class AppointmentCompletedMessage : NotificationMessage;

public class PaymentCreatedMessage : NotificationMessage;

public class PaymentPaidMessage : NotificationMessage;

public class PaymentFailedMessage : NotificationMessage;

public class PaymentRefundedMessage : NotificationMessage;
