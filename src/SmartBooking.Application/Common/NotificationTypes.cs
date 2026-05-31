namespace SmartBooking.Application.Common;

public static class NotificationTypes
{
    public const string AppointmentCreated = "appointment.created";
    public const string AppointmentConfirmed = "appointment.confirmed";
    public const string AppointmentCancelled = "appointment.cancelled";
    public const string AppointmentCompleted = "appointment.completed";
    public const string PaymentCreated = "payment.created";
    public const string PaymentPaid = "payment.paid";
    public const string PaymentFailed = "payment.failed";
    public const string PaymentRefunded = "payment.refunded";
}
