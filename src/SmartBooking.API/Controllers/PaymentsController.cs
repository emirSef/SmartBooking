using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/payments")]
[Authorize]
public class PaymentsController : ControllerBase
{
    private readonly IPaymentService _paymentService;
    private readonly IStripePaymentService _stripePaymentService;

    public PaymentsController(
        IPaymentService paymentService,
        IStripePaymentService stripePaymentService)
    {
        _paymentService = paymentService;
        _stripePaymentService = stripePaymentService;
    }

    /// <summary>Returns paginated payments scoped by user role.</summary>
    [HttpGet]
    public async Task<ActionResult<PagedResult<PaymentDto>>> GetAll(
        [FromQuery] PaymentFilterRequest filter,
        CancellationToken cancellationToken)
    {
        var result = await _paymentService.GetPagedAsync(filter, GetCurrentUser(), cancellationToken);
        return Ok(result);
    }

    /// <summary>Returns payment details by id.</summary>
    [HttpGet("{id:guid}")]
    public async Task<ActionResult<PaymentDetailsDto>> GetById(Guid id, CancellationToken cancellationToken)
    {
        var payment = await _paymentService.GetByIdAsync(id, GetCurrentUser(), cancellationToken);
        if (payment is null)
        {
            return NotFound();
        }

        return Ok(payment);
    }

    /// <summary>Admin manually marks an unpaid or failed payment as paid (non-Stripe testing).</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/mark-paid")]
    public async Task<ActionResult<PaymentDetailsDto>> MarkPaid(
        Guid id,
        [FromBody] MarkPaymentPaidRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await _paymentService.MarkPaidAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(payment);
    }

    /// <summary>Admin manually marks a payment as failed (non-Stripe testing).</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/fail")]
    public async Task<ActionResult<PaymentDetailsDto>> Fail(
        Guid id,
        [FromBody] FailPaymentRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await _paymentService.FailAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(payment);
    }

    /// <summary>Admin manually refunds a paid payment without Stripe (non-Stripe testing).</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/refund")]
    public async Task<ActionResult<PaymentDetailsDto>> Refund(
        Guid id,
        [FromBody] RefundPaymentRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await _paymentService.RefundAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(payment);
    }

    /// <summary>Admin refunds a paid Stripe payment through the Stripe API.</summary>
    [Authorize(Roles = "Admin")]
    [HttpPost("{id:guid}/stripe/refund")]
    public async Task<ActionResult<PaymentDetailsDto>> StripeRefund(
        Guid id,
        [FromBody] RefundPaymentRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await _stripePaymentService.RefundAsync(id, request, GetCurrentUser(), cancellationToken);
        return Ok(payment);
    }

    /// <summary>Verifies a Stripe payment intent status with Stripe before updating local payment state.</summary>
    [HttpPost("{id:guid}/stripe/verify")]
    public async Task<ActionResult<PaymentDetailsDto>> VerifyStripePayment(
        Guid id,
        CancellationToken cancellationToken)
    {
        var payment = await _stripePaymentService.VerifyStripePaymentAsync(id, GetCurrentUser(), cancellationToken);
        return Ok(payment);
    }

    private CurrentUserContext GetCurrentUser()
    {
        var userIdClaim = User.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? throw new UnauthorizedAccessException("User id claim is missing.");

        return new CurrentUserContext
        {
            UserId = Guid.Parse(userIdClaim),
            Roles = User.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList()
        };
    }
}
