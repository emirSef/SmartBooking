using Microsoft.AspNetCore.Mvc;

namespace SmartBooking.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class HealthController : ControllerBase
{
    [HttpGet]
    public IActionResult Get()
    {
        return Ok(new { status = "Healthy", service = "SmartBooking.API" });
    }
}
