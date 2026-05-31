using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/payments/stripe")]
public class StripePaymentsController : ControllerBase
{
    private readonly IStripePaymentService _stripePaymentService;

    public StripePaymentsController(IStripePaymentService stripePaymentService)
    {
        _stripePaymentService = stripePaymentService;
    }

    /// <summary>Stripe webhook endpoint. Validates signature and updates payment status.</summary>
    [AllowAnonymous]
    [HttpPost("webhook")]
    public async Task<IActionResult> Webhook(CancellationToken cancellationToken)
    {
        using var reader = new StreamReader(HttpContext.Request.Body);
        var json = await reader.ReadToEndAsync(cancellationToken);
        var signature = Request.Headers["Stripe-Signature"].ToString();

        await _stripePaymentService.HandleWebhookAsync(json, signature, cancellationToken);
        return Ok();
    }
}
