using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class PaymentMethod : LookupEntity
{
    public ICollection<Payment> Payments { get; set; } = new List<Payment>();
}
