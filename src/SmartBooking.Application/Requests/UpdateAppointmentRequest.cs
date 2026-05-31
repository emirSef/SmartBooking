using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class UpdateAppointmentRequest
{
    public DateTime? StartAt { get; set; }
    public Guid? TechnicianId { get; set; }

    [MaxLength(1000)]
    public string? Notes { get; set; }
}
