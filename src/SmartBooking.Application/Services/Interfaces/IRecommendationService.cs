using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IRecommendationService
{
    Task<RecommendationDto> GetRecommendationsAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RecommendedServiceDto>> GetRecommendedServicesAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<RecommendationDto> GenerateAsync(
        GenerateRecommendationRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PagedResult<RecommendationLogDto>> GetLogsAsync(
        RecommendationFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
