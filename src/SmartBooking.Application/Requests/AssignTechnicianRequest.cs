using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class AssignTechnicianRequest
{
    public Guid? TechnicianId { get; set; }
}
