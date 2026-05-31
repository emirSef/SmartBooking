namespace SmartBooking.Core.Interfaces;

public interface IPaymentMethodRepository
{
    Task<bool> ExistsActiveAsync(int paymentMethodId, CancellationToken cancellationToken = default);
}
