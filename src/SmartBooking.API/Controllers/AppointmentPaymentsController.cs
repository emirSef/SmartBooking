using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/appointments/{appointmentId:guid}/payment")]
[Authorize]
public class AppointmentPaymentsController : ControllerBase
{
    private readonly IPaymentService _paymentService;
    private readonly IStripePaymentService _stripePaymentService;

    public AppointmentPaymentsController(
        IPaymentService paymentService,
        IStripePaymentService stripePaymentService)
    {
        _paymentService = paymentService;
        _stripePaymentService = stripePaymentService;
    }

    /// <summary>Returns payment for an appointment.</summary>
    [HttpGet]
    public async Task<ActionResult<PaymentDetailsDto>> GetByAppointment(
        Guid appointmentId,
        CancellationToken cancellationToken)
    {
        var payment = await _paymentService.GetByAppointmentIdAsync(appointmentId, GetCurrentUser(), cancellationToken);
        if (payment is null)
        {
            return NotFound();
        }

        return Ok(payment);
    }

    /// <summary>Returns full payment history for an appointment, newest first.</summary>
    [HttpGet("~/api/appointments/{appointmentId:guid}/payments")]
    public async Task<ActionResult<IReadOnlyList<PaymentHistoryItemDto>>> GetHistory(
        Guid appointmentId,
        CancellationToken cancellationToken)
    {
        var history = await _paymentService.GetHistoryByAppointmentIdAsync(
            appointmentId,
            GetCurrentUser(),
            cancellationToken);

        return Ok(history);
    }

    /// <summary>Creates a payment for a confirmed or completed appointment.</summary>
    [HttpPost("create")]
    public async Task<ActionResult<PaymentDetailsDto>> Create(
        Guid appointmentId,
        [FromBody] CreatePaymentRequest request,
        CancellationToken cancellationToken)
    {
        var payment = await _paymentService.CreateForAppointmentAsync(
            appointmentId,
            request,
            GetCurrentUser(),
            cancellationToken);

        return CreatedAtAction(
            nameof(PaymentsController.GetById),
            "Payments",
            new { id = payment.Id },
            payment);
    }

    /// <summary>Creates a Stripe PaymentIntent for a confirmed appointment.</summary>
    [HttpPost("stripe/create-intent")]
    public async Task<ActionResult<StripePaymentIntentDto>> CreateStripeIntent(
        Guid appointmentId,
        CancellationToken cancellationToken)
    {
        var result = await _stripePaymentService.CreatePaymentIntentAsync(
            appointmentId,
            GetCurrentUser(),
            cancellationToken);

        return Ok(result);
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
