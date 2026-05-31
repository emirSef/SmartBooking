using SmartBooking.Application.DTOs;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class LookupService : ILookupService
{
    private readonly IUserRepository _userRepository;
    private readonly ITechnicianRepository _technicianRepository;

    public LookupService(IUserRepository userRepository, ITechnicianRepository technicianRepository)
    {
        _userRepository = userRepository;
        _technicianRepository = technicianRepository;
    }

    public async Task<IReadOnlyList<LookupItemDto>> GetCustomersAsync(CancellationToken cancellationToken = default)
    {
        var customers = await _userRepository.GetActiveCustomersAsync(cancellationToken);

        return customers
            .Select(customer => new LookupItemDto
            {
                Id = customer.Id,
                Name = $"{customer.FirstName} {customer.LastName}".Trim(),
                Email = customer.Email
            })
            .OrderBy(customer => customer.Name)
            .ToList();
    }

    public async Task<IReadOnlyList<LookupItemDto>> GetTechniciansAsync(CancellationToken cancellationToken = default)
    {
        var technicians = await _technicianRepository.GetActiveTechniciansAsync(cancellationToken);

        return technicians
            .Select(technician => new LookupItemDto
            {
                Id = technician.Id,
                Name = $"{technician.User.FirstName} {technician.User.LastName}".Trim()
            })
            .OrderBy(technician => technician.Name)
            .ToList();
    }
}
