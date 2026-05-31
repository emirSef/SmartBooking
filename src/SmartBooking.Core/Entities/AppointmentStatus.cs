using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class AppointmentStatus : LookupEntity
{
    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
}
