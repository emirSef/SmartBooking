using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class CreateAppointmentRequest
{
    public Guid? CustomerId { get; set; }

    [Required]
    public Guid ServiceId { get; set; }

    [Required]
    public DateTime StartAt { get; set; }

    public Guid? TechnicianId { get; set; }

    [MaxLength(1000)]
    public string? Notes { get; set; }
}
