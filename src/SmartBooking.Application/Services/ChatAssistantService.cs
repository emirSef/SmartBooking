using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Common;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ChatAssistantService : IChatAssistantService
{
    private readonly IServiceRepository _serviceRepository;
    private readonly IRecommendationService _recommendationService;
    private readonly IAvailabilityService _availabilityService;

    public ChatAssistantService(
        IServiceRepository serviceRepository,
        IRecommendationService recommendationService,
        IAvailabilityService availabilityService)
    {
        _serviceRepository = serviceRepository;
        _recommendationService = recommendationService;
        _availabilityService = availabilityService;
    }

    public async Task<ChatAssistantResponse> GenerateResponseAsync(
        string userMessage,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var normalized = userMessage.ToLowerInvariant();

        if (ContainsAny(normalized, "recommend service", "recommendation", "suggest service"))
        {
            return await BuildRecommendationResponseAsync(currentUser, cancellationToken);
        }

        if (ContainsAny(normalized, "payment", "paid", "refund", "pay", "invoice"))
        {
            return new ChatAssistantResponse
            {
                Content =
                    "You can view payment details for your appointments under Payments in SmartBooking. " +
                    "After an appointment is confirmed, a payment can be created and tracked through statuses such as Unpaid, Paid, Failed, or Refunded. " +
                    "If you need help with a specific payment, open the appointment and check its payment status."
            };
        }

        if (ContainsAny(normalized, "appointment", "available", "availability", "free slot", "time", "booking", "book", "schedule", "slot", "termin", "slobod"))
        {
            return await BuildBookingResponseAsync(normalized, cancellationToken);
        }

        if (ContainsAny(normalized, "slow", "overheating", "overheat", "laptop", "pc", "computer", "freeze", "lag"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "diagnostic", "repair" },
                "Performance and overheating issues are often caused by dust buildup, failing fans, malware, or hardware stress. A diagnostic check can identify the root cause.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "internet", "router", "wifi", "wi-fi", "network", "connection"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "network", "wifi", "router" },
                "Network and Wi-Fi problems can come from router configuration, adapter issues, or local connectivity problems. We can configure and troubleshoot your setup.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "install", "windows", "software", "program", "application", "setup"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "software", "install" },
                "We can install operating systems, drivers, and essential software safely and configure everything for everyday use.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "screen", "display", "monitor", "flicker", "black screen"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "screen", "display", "repair" },
                "Display issues may indicate a damaged screen, loose cable, or graphics problem. A repair can restore proper display quality.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "virus", "malware", "maintenance", "clean", "update"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "maintenance", "clean" },
                "Routine maintenance helps with updates, cleanup, and optimization to keep your device running smoothly.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "upgrade", "ram", "ssd", "hardware", "memory", "storage"))
        {
            return await BuildServiceRecommendationAsync(
                new[] { "upgrade", "hardware" },
                "If your device feels slow or runs out of storage, a RAM or SSD upgrade can significantly improve performance.",
                cancellationToken);
        }

        return new ChatAssistantResponse
        {
            Content =
                "I can help you find a suitable repair service, check free appointment slots, or answer payment questions. " +
                "Try describing your device problem, for example: \"My laptop is overheating and slow\", " +
                "or ask: \"Which slots are free tomorrow for Computer Repair?\""
        };
    }

    private async Task<ChatAssistantResponse> BuildRecommendationResponseAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken)
    {
        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            return new ChatAssistantResponse
            {
                Content = "Personalized service recommendations are available for customers. Please log in as a customer to use this feature."
            };
        }

        var recommendations = await _recommendationService.GetRecommendedServicesAsync(currentUser, cancellationToken);
        if (recommendations.Count == 0)
        {
            return new ChatAssistantResponse
            {
                Content =
                    "I do not have personalized recommendations yet. Browse our active services or book an appointment to get tailored suggestions."
            };
        }

        var top = recommendations[0];
        var service = await _serviceRepository.GetByIdWithCategoryAsync(top.ServiceId, cancellationToken);
        if (service is null)
        {
            return new ChatAssistantResponse
            {
                Content = $"Based on your history, I recommend {top.Name}. {top.Reason}"
            };
        }

        return BuildServiceRecommendation(service, top.Reason);
    }

    /// <summary>
    /// Answers availability/booking questions with REAL free slots from the
    /// availability service. Tries to match an active service name in the
    /// message and a date ("today"/"tomorrow", default tomorrow).
    /// </summary>
    private async Task<ChatAssistantResponse> BuildBookingResponseAsync(
        string normalizedMessage,
        CancellationToken cancellationToken)
    {
        var activeServices = await _serviceRepository.GetActiveWithCategoryAsync(cancellationToken);
        if (activeServices.Count == 0)
        {
            return new ChatAssistantResponse
            {
                Content = "There are no active services at the moment. Please contact support."
            };
        }

        var matchedService = activeServices.FirstOrDefault(s =>
            normalizedMessage.Contains(s.Name.ToLowerInvariant()));

        var date = ResolveRequestedDate(normalizedMessage);

        if (matchedService is null)
        {
            var serviceList = string.Join(", ", activeServices.Take(6).Select(s => s.Name));
            return new ChatAssistantResponse
            {
                Content =
                    "I can check real free slots for you. Which service are you interested in? " +
                    $"Active services: {serviceList}. " +
                    "For example, ask: \"Which slots are free tomorrow for " + activeServices[0].Name + "?\""
            };
        }

        var availability = await _availabilityService.GetAvailableSlotsAsync(
            matchedService.Id, date, cancellationToken);

        if (availability.Slots.Count == 0)
        {
            return new ChatAssistantResponse
            {
                Content =
                    $"There are no free slots for {matchedService.Name} on {date:yyyy-MM-dd}. " +
                    "Try another date or open the service in the app to see the full availability calendar.",
                RecommendedService = MapToRecommendedService(matchedService,
                    "You can open this service to pick a different date.")
            };
        }

        var slotPreview = string.Join(", ", availability.Slots
            .Take(6)
            .Select(s => s.LocalStartAt.ToString("HH:mm")));

        return new ChatAssistantResponse
        {
            Content =
                $"Free slots for {matchedService.Name} on {date:yyyy-MM-dd}: {slotPreview}" +
                (availability.Slots.Count > 6 ? $" and {availability.Slots.Count - 6} more." : ".") +
                " Open the service below to book one of these times.",
            RecommendedService = MapToRecommendedService(matchedService,
                $"Free slots available on {date:yyyy-MM-dd}.")
        };
    }

    private static DateOnly ResolveRequestedDate(string normalizedMessage)
    {
        var todayLocal = DateOnly.FromDateTime(BusinessTime.ToBusinessTime(DateTime.UtcNow));

        if (ContainsAny(normalizedMessage, "today", "danas"))
        {
            return todayLocal;
        }

        // Default to tomorrow - the most common intent for "free slots" questions.
        return todayLocal.AddDays(1);
    }

    private async Task<ChatAssistantResponse> BuildServiceRecommendationAsync(
        string[] keywords,
        string explanation,
        CancellationToken cancellationToken)
    {
        var services = await _serviceRepository.GetActiveWithCategoryAsync(cancellationToken);

        // Match against live data instead of hardcoded service names.
        var service = services.FirstOrDefault(s => keywords.Any(k =>
                s.Name.Contains(k, StringComparison.OrdinalIgnoreCase) ||
                (s.Description?.Contains(k, StringComparison.OrdinalIgnoreCase) ?? false)))
            ?? services.FirstOrDefault();

        if (service is null)
        {
            return new ChatAssistantResponse
            {
                Content = $"{explanation} Please contact support to confirm availability."
            };
        }

        return BuildServiceRecommendation(service, explanation);
    }

    private static ChatAssistantResponse BuildServiceRecommendation(Service service, string explanation)
    {
        return new ChatAssistantResponse
        {
            Content =
                $"I recommend {service.Name}. {explanation} " +
                $"Price: {service.Price:0.00} KM. Duration: {service.DurationMinutes} minutes. " +
                "You can open the service below to book it.",
            RecommendedService = MapToRecommendedService(service, explanation)
        };
    }

    private static ChatRecommendedServiceDto MapToRecommendedService(Service service, string explanation)
    {
        return new ChatRecommendedServiceDto
        {
            ServiceId = service.Id,
            Name = service.Name,
            Price = service.Price,
            DurationMinutes = service.DurationMinutes,
            Explanation = explanation
        };
    }

    private static bool ContainsAny(string text, params string[] keywords)
    {
        return keywords.Any(keyword => text.Contains(keyword, StringComparison.OrdinalIgnoreCase));
    }
}
