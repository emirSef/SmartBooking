using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class PaymentMethodRepository : IPaymentMethodRepository
{
    private readonly ApplicationDbContext _context;

    public PaymentMethodRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<bool> ExistsActiveAsync(int paymentMethodId, CancellationToken cancellationToken = default)
    {
        return await _context.PaymentMethods
            .AnyAsync(pm => pm.Id == paymentMethodId && pm.IsActive, cancellationToken);
    }
}
