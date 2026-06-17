using SmartBooking.Application.DTOs;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Common;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class LookupService : ILookupService
{
    private readonly IUserRepository _userRepository;
    private readonly ITechnicianRepository _technicianRepository;
    private readonly ICityRepository _cityRepository;
    private readonly ISystemLookupRepository _systemLookupRepository;

    public LookupService(
        IUserRepository userRepository,
        ITechnicianRepository technicianRepository,
        ICityRepository cityRepository,
        ISystemLookupRepository systemLookupRepository)
    {
        _userRepository = userRepository;
        _technicianRepository = technicianRepository;
        _cityRepository = cityRepository;
        _systemLookupRepository = systemLookupRepository;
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

    public async Task<IReadOnlyList<LookupItemDto>> GetCitiesAsync(CancellationToken cancellationToken = default)
    {
        var (cities, _) = await _cityRepository.GetPagedAsync(
            search: null,
            isActive: true,
            page: 1,
            pageSize: 1000,
            cancellationToken);

        return cities
            .Select(city => new LookupItemDto
            {
                Id = city.Id,
                Name = city.Name
            })
            .OrderBy(city => city.Name)
            .ToList();
    }

    public async Task<SystemLookupsDto> GetSystemLookupsAsync(CancellationToken cancellationToken = default)
    {
        var appointmentStatuses = await _systemLookupRepository.GetAppointmentStatusesAsync(cancellationToken);
        var paymentStatuses = await _systemLookupRepository.GetPaymentStatusesAsync(cancellationToken);
        var paymentMethods = await _systemLookupRepository.GetPaymentMethodsAsync(cancellationToken);
        var roles = await _systemLookupRepository.GetRolesAsync(cancellationToken);

        return new SystemLookupsDto
        {
            AppointmentStatuses = MapItems(appointmentStatuses),
            PaymentStatuses = MapItems(paymentStatuses),
            PaymentMethods = MapItems(paymentMethods),
            Roles = MapItems(roles)
        };
    }

    private static List<SystemLookupItemDto> MapItems(IReadOnlyList<LookupEntity> items)
        => items
            .Select(item => new SystemLookupItemDto
            {
                Id = item.Id,
                Name = item.Name,
                Code = item.Code,
                IsActive = item.IsActive
            })
            .ToList();
}
