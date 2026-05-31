using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class CancelAppointmentRequest
{
    [MaxLength(500)]
    public string? CancellationReason { get; set; }
}
