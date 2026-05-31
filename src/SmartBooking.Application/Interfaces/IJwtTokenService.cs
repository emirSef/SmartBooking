using SmartBooking.Core.Entities;

namespace SmartBooking.Application.Interfaces;

public interface IJwtTokenService
{
    string GenerateToken(User user);
}
