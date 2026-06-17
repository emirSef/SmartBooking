using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Interfaces;
using SmartBooking.Application.Messaging;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class RecommendationService : IRecommendationService
{
    private const decimal CategoryMatchScore = 40m;
    private const decimal PopularityScore = 25m;
    private const decimal HighRatingScore = 20m;
    private const decimal SearchHistoryScore = 15m;
    private const decimal SimilarHistoryScore = 20m;
    private const decimal RepeatBookingPenalty = 30m;
    private const double HighRatingThreshold = 4.0;
    private const int DefaultLimit = 10;
    private const int MaxLimit = 20;

    private readonly IRecommendationLogRepository _logRepository;
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IServiceRepository _serviceRepository;
    private readonly ISearchHistoryRepository _searchHistoryRepository;
    private readonly IReviewRepository _reviewRepository;
    private readonly IUserRepository _userRepository;
    private readonly IMessagePublisher _messagePublisher;

    public RecommendationService(
        IRecommendationLogRepository logRepository,
        IAppointmentRepository appointmentRepository,
        IServiceRepository serviceRepository,
        ISearchHistoryRepository searchHistoryRepository,
        IReviewRepository reviewRepository,
        IUserRepository userRepository,
        IMessagePublisher messagePublisher)
    {
        _logRepository = logRepository;
        _appointmentRepository = appointmentRepository;
        _serviceRepository = serviceRepository;
        _searchHistoryRepository = searchHistoryRepository;
        _reviewRepository = reviewRepository;
        _userRepository = userRepository;
        _messagePublisher = messagePublisher;
    }

    public async Task<RecommendationDto> GetRecommendationsAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var userId = ResolveTargetUserId(currentUser);
        await EnsureUserExistsAsync(userId, cancellationToken);

        var latestLogs = await _logRepository.GetLatestBatchForUserAsync(userId, cancellationToken);
        if (latestLogs.Count == 0)
        {
            var computed = await ComputeRecommendationsAsync(userId, DefaultLimit, cancellationToken);
            return BuildRecommendationDto(userId, null, computed);
        }

        var services = latestLogs
            .Where(l => l.ServiceId.HasValue && l.Service is not null)
            .Select(MapLogToRecommendedService)
            .ToList();

        return BuildRecommendationDto(userId, latestLogs[0].CreatedAt, services);
    }

    public async Task<IReadOnlyList<RecommendedServiceDto>> GetRecommendedServicesAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var recommendation = await GetRecommendationsAsync(currentUser, cancellationToken);
        return recommendation.Services;
    }

    public async Task<RecommendationDto> GenerateAsync(
        GenerateRecommendationRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanGenerate(currentUser);

        var userId = currentUser.UserId;
        await EnsureUserExistsAsync(userId, cancellationToken);

        var limit = NormalizeLimit(request.Limit);
        var recommendations = await ComputeRecommendationsAsync(userId, limit, cancellationToken);
        var generatedAt = DateTime.UtcNow;

        var logs = recommendations.Select(r => new RecommendationLog
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            ServiceId = r.ServiceId,
            RecommendationType = r.RecommendationType,
            Score = r.Score,
            Context = r.Reason,
            CreatedAt = generatedAt
        }).ToList();

        if (logs.Count > 0)
        {
            await _logRepository.AddRangeAsync(logs, cancellationToken);
            await _logRepository.SaveChangesAsync(cancellationToken);
        }

        await PublishGeneratedNotificationAsync(userId, cancellationToken);

        return BuildRecommendationDto(userId, generatedAt, recommendations);
    }

    public async Task<PagedResult<RecommendationLogDto>> GetLogsAsync(
        RecommendationFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanViewLogs(currentUser);

        var queryFilter = BuildLogQueryFilter(filter, currentUser);
        var (items, totalCount) = await _logRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<RecommendationLogDto>
        {
            Items = items.Select(MapLogToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    private async Task<IReadOnlyList<RecommendedServiceDto>> ComputeRecommendationsAsync(
        Guid userId,
        int limit,
        CancellationToken cancellationToken)
    {
        var appointments = await _appointmentRepository.GetByCustomerIdAsync(userId, cancellationToken);
        var searchQueries = await _searchHistoryRepository.GetRecentQueriesByUserIdAsync(userId, cancellationToken: cancellationToken);
        var activeServices = await _serviceRepository.GetActiveWithCategoryAsync(cancellationToken);
        var completedCounts = await _appointmentRepository.GetCompletedAppointmentCountsByServiceAsync(cancellationToken);
        var ratings = await _reviewRepository.GetApprovedRatingsByServiceIdsAsync(
            activeServices.Select(s => s.Id),
            cancellationToken);

        var bookedCategoryIds = appointments
            .Select(a => a.Service.ServiceCategoryId)
            .Distinct()
            .ToHashSet();

        var userServiceCounts = appointments
            .GroupBy(a => a.ServiceId)
            .ToDictionary(g => g.Key, g => g.Count());

        var popularServiceIds = completedCounts
            .OrderByDescending(x => x.Value)
            .Take(Math.Max(3, limit))
            .Select(x => x.Key)
            .ToHashSet();

        var scored = new List<RecommendedServiceDto>();

        foreach (var service in activeServices)
        {
            var bookingCount = userServiceCounts.GetValueOrDefault(service.Id);

            decimal score = 0m;
            var reasons = new List<string>();
            var recommendationType = RecommendationTypes.Hybrid;

            if (bookedCategoryIds.Contains(service.ServiceCategoryId))
            {
                score += CategoryMatchScore;
                reasons.Add(
                    $"Recommended because you previously booked services from {service.ServiceCategory.Name} category.");
            }

            if (popularServiceIds.Contains(service.Id) && completedCounts.GetValueOrDefault(service.Id) > 0)
            {
                score += PopularityScore;
                reasons.Add("Recommended because this service is popular among SmartBooking users.");
            }

            if (appointments.Count > 0 && !bookedCategoryIds.Contains(service.ServiceCategoryId))
            {
                score += SimilarHistoryScore;
                // Honest wording: this is category exploration, not collaborative
                // filtering against similar users.
                reasons.Add(
                    $"Recommended so you can explore {service.Name}, a popular category you have not booked yet.");
            }

            ratings.TryGetValue(service.Id, out var ratingSummary);
            if (ratingSummary is { AverageRating: >= HighRatingThreshold })
            {
                score += HighRatingScore;
                reasons.Add("Recommended because this service has high ratings from other users.");
            }

            if (MatchesSearchHistory(service, searchQueries))
            {
                score += SearchHistoryScore;
                reasons.Add(
                    $"Recommended because you searched for {GetMatchingSearchTerm(service, searchQueries)} recently.");
            }
            else if (MatchesBookedCategorySearch(service, searchQueries, appointments))
            {
                score += SearchHistoryScore;
                reasons.Add(
                    $"Recommended because you searched for {GetMatchingSearchTerm(service, searchQueries)} recently.");
            }

            if (bookingCount >= 3)
            {
                score -= RepeatBookingPenalty * (bookingCount - 2);
                reasons.Add("Score reduced because you have already booked this service multiple times.");
            }

            if (reasons.Count == 0 || score <= 0)
            {
                continue;
            }

            scored.Add(new RecommendedServiceDto
            {
                ServiceId = service.Id,
                Name = service.Name,
                ServiceCategoryId = service.ServiceCategoryId,
                CategoryName = service.ServiceCategory.Name,
                Price = service.Price,
                DurationMinutes = service.DurationMinutes,
                AverageRating = ratingSummary?.AverageRating,
                Score = score,
                Reason = string.Join(" ", reasons),
                RecommendationType = recommendationType
            });
        }

        if (scored.Count == 0)
        {
            scored = BuildFallbackRecommendations(activeServices, completedCounts, ratings, limit);
        }
        else
        {
            scored = scored
                .OrderByDescending(r => r.Score)
                .ThenByDescending(r => r.AverageRating ?? 0)
                .Take(limit)
                .ToList();
        }

        return scored;
    }

    private static List<RecommendedServiceDto> BuildFallbackRecommendations(
        IReadOnlyList<Service> activeServices,
        Dictionary<Guid, int> completedCounts,
        IReadOnlyDictionary<Guid, ServiceRatingSummary> ratings,
        int limit)
    {
        return activeServices
            .OrderByDescending(s => completedCounts.GetValueOrDefault(s.Id))
            .ThenByDescending(s => ratings.TryGetValue(s.Id, out var r) ? r.AverageRating : 0)
            .Take(limit)
            .Select(service =>
            {
                ratings.TryGetValue(service.Id, out var ratingSummary);
                return new RecommendedServiceDto
                {
                    ServiceId = service.Id,
                    Name = service.Name,
                    ServiceCategoryId = service.ServiceCategoryId,
                    CategoryName = service.ServiceCategory.Name,
                    Price = service.Price,
                    DurationMinutes = service.DurationMinutes,
                    AverageRating = ratingSummary?.AverageRating,
                    Score = PopularityScore,
                    Reason = "Recommended because this service is popular among SmartBooking users.",
                    RecommendationType = RecommendationTypes.Fallback
                };
            })
            .ToList();
    }

    private static bool MatchesBookedCategorySearch(
        Service service,
        IReadOnlyList<string> searchQueries,
        IReadOnlyList<Appointment> appointments)
    {
        foreach (var appointment in appointments)
        {
            var categoryName = appointment.Service.ServiceCategory.Name;
            foreach (var query in searchQueries)
            {
                if (string.IsNullOrWhiteSpace(query))
                {
                    continue;
                }

                if (categoryName.Contains(query, StringComparison.OrdinalIgnoreCase)
                    || query.Contains(categoryName, StringComparison.OrdinalIgnoreCase))
                {
                    if (service.ServiceCategoryId == appointment.Service.ServiceCategoryId)
                    {
                        return true;
                    }
                }
            }
        }

        return false;
    }

    private static bool MatchesSearchHistory(Service service, IReadOnlyList<string> searchQueries)
    {
        return searchQueries.Any(query => MatchesSearchTerm(service, query));
    }

    private static string GetMatchingSearchTerm(Service service, IReadOnlyList<string> searchQueries)
    {
        return searchQueries.FirstOrDefault(query => MatchesSearchTerm(service, query)) ?? "related services";
    }

    private static bool MatchesSearchTerm(Service service, string query)
    {
        if (string.IsNullOrWhiteSpace(query))
        {
            return false;
        }

        var normalized = query.Trim();
        return service.Name.Contains(normalized, StringComparison.OrdinalIgnoreCase)
            || service.ServiceCategory.Name.Contains(normalized, StringComparison.OrdinalIgnoreCase)
            || service.Description.Contains(normalized, StringComparison.OrdinalIgnoreCase);
    }

    private static RecommendationDto BuildRecommendationDto(
        Guid userId,
        DateTime? generatedAt,
        IReadOnlyList<RecommendedServiceDto> services)
    {
        return new RecommendationDto
        {
            UserId = userId,
            GeneratedAt = generatedAt,
            TotalCount = services.Count,
            Services = services
        };
    }

    private static RecommendedServiceDto MapLogToRecommendedService(RecommendationLog log)
    {
        return new RecommendedServiceDto
        {
            ServiceId = log.ServiceId!.Value,
            Name = log.Service!.Name,
            ServiceCategoryId = log.Service.ServiceCategoryId,
            CategoryName = log.Service.ServiceCategory.Name,
            Price = log.Service.Price,
            DurationMinutes = log.Service.DurationMinutes,
            Score = log.Score ?? 0m,
            Reason = log.Context ?? string.Empty,
            RecommendationType = log.RecommendationType
        };
    }

    private static RecommendationLogDto MapLogToDto(RecommendationLog log)
    {
        return new RecommendationLogDto
        {
            Id = log.Id,
            UserId = log.UserId,
            UserName = $"{log.User.FirstName} {log.User.LastName}".Trim(),
            ServiceId = log.ServiceId,
            ServiceName = log.Service?.Name,
            RecommendationType = log.RecommendationType,
            Score = log.Score,
            Context = log.Context,
            CreatedAt = log.CreatedAt
        };
    }

    private static RecommendationLogQueryFilter BuildLogQueryFilter(
        RecommendationFilterRequest filter,
        CurrentUserContext currentUser)
    {
        var queryFilter = new RecommendationLogQueryFilter
        {
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Page = filter.Page,
            PageSize = filter.PageSize
        };

        if (currentUser.IsAdmin)
        {
            queryFilter.UserId = filter.UserId;
        }
        else
        {
            queryFilter.UserId = currentUser.UserId;
        }

        return queryFilter;
    }

    private static void EnsureCanGenerate(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot generate customer recommendations.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to generate recommendations.");
        }
    }

    private static void EnsureCanViewLogs(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot view recommendation logs.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to view recommendation logs.");
        }
    }

    private static Guid ResolveTargetUserId(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot access recommendations.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to access recommendations.");
        }

        return currentUser.UserId;
    }

    private async Task EnsureUserExistsAsync(Guid userId, CancellationToken cancellationToken)
    {
        var user = await _userRepository.GetByIdAsync(userId, cancellationToken);
        if (user is null)
        {
            throw new NotFoundException("User not found.");
        }
    }

    private static int NormalizeLimit(int limit)
    {
        if (limit < 1)
        {
            throw new ValidationException("Limit must be at least 1.");
        }

        return limit > MaxLimit ? MaxLimit : limit;
    }

    private async Task PublishGeneratedNotificationAsync(Guid userId, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new NotificationMessage
        {
            UserId = userId,
            Title = "New Recommendations",
            Message = "New service recommendations are available.",
            NotificationType = "recommendations.generated",
            CreatedAt = DateTime.UtcNow
        }, cancellationToken);
    }
}
