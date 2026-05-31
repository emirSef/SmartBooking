using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ChatAssistantService : IChatAssistantService
{
    private const string ScreenReplacementServiceName = "Screen Replacement";
    private const string ComputerRepairServiceName = "Computer Repair";

    private readonly IServiceRepository _serviceRepository;
    private readonly IRecommendationService _recommendationService;

    public ChatAssistantService(
        IServiceRepository serviceRepository,
        IRecommendationService recommendationService)
    {
        _serviceRepository = serviceRepository;
        _recommendationService = recommendationService;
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

        if (ContainsAny(normalized, "appointment", "available", "time", "booking", "book", "schedule", "slot"))
        {
            return await BuildBookingResponseAsync(cancellationToken);
        }

        if (ContainsAny(normalized, "slow", "overheating", "overheat", "laptop", "pc", "computer", "freeze", "lag"))
        {
            return await BuildServiceRecommendationAsync(
                "PC Diagnostic",
                "Performance and overheating issues are often caused by dust buildup, failing fans, malware, or hardware stress. A diagnostic check can identify the root cause.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "internet", "router", "wifi", "wi-fi", "network", "connection"))
        {
            return await BuildServiceRecommendationAsync(
                "Network Setup",
                "Network and Wi-Fi problems can come from router configuration, adapter issues, or local connectivity problems. We can configure and troubleshoot your setup.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "install", "windows", "software", "program", "application", "setup"))
        {
            return await BuildServiceRecommendationAsync(
                "Software Installation",
                "We can install operating systems, drivers, and essential software safely and configure everything for everyday use.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "screen", "display", "monitor", "flicker", "black screen"))
        {
            var screenService = await FindActiveServiceByNameAsync(ScreenReplacementServiceName, cancellationToken);
            if (screenService is not null)
            {
                return BuildServiceRecommendation(screenService,
                    "Display issues may indicate a damaged screen, loose cable, or graphics problem. Screen replacement can restore proper display quality.");
            }

            return await BuildServiceRecommendationAsync(
                ComputerRepairServiceName,
                "Display issues may indicate a damaged screen, loose cable, or graphics problem. Our repair service can inspect and fix the issue.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "virus", "malware", "maintenance", "clean", "update"))
        {
            return await BuildServiceRecommendationAsync(
                "Maintenance Service",
                "Routine maintenance helps with updates, cleanup, and optimization to keep your device running smoothly.",
                cancellationToken);
        }

        if (ContainsAny(normalized, "upgrade", "ram", "ssd", "hardware", "memory", "storage"))
        {
            return await BuildServiceRecommendationAsync(
                "Hardware Upgrade",
                "If your device feels slow or runs out of storage, a RAM or SSD upgrade can significantly improve performance.",
                cancellationToken);
        }

        return new ChatAssistantResponse
        {
            Content =
                "I can help you find a suitable repair service, check how to book an appointment, or answer payment questions. " +
                "Try describing your device problem, for example: \"My laptop is overheating and slow\", or ask about appointments or payments."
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

    private async Task<ChatAssistantResponse> BuildBookingResponseAsync(CancellationToken cancellationToken)
    {
        var activeServices = await _serviceRepository.GetActiveWithCategoryAsync(cancellationToken);
        var serviceList = activeServices.Count == 0
            ? "Please contact support for available services."
            : string.Join(", ", activeServices.Take(5).Select(s => s.Name));

        return new ChatAssistantResponse
        {
            Content =
                "To book an appointment, choose a service, pick an available date and time, and optionally select a technician. " +
                $"Available services include: {serviceList}. " +
                "Appointments can be created from the Appointments section once you are logged in as a customer."
        };
    }

    private async Task<ChatAssistantResponse> BuildServiceRecommendationAsync(
        string serviceName,
        string explanation,
        CancellationToken cancellationToken)
    {
        var service = await FindActiveServiceByNameAsync(serviceName, cancellationToken);
        if (service is null)
        {
            return new ChatAssistantResponse
            {
                Content = $"I recommend {serviceName}. {explanation} Please contact support to confirm availability."
            };
        }

        return BuildServiceRecommendation(service, explanation);
    }

    private async Task<Service?> FindActiveServiceByNameAsync(
        string serviceName,
        CancellationToken cancellationToken)
    {
        var services = await _serviceRepository.GetActiveWithCategoryAsync(cancellationToken);
        return services.FirstOrDefault(s =>
            s.Name.Equals(serviceName, StringComparison.OrdinalIgnoreCase));
    }

    private static ChatAssistantResponse BuildServiceRecommendation(Service service, string explanation)
    {
        var recommended = new ChatRecommendedServiceDto
        {
            ServiceId = service.Id,
            Name = service.Name,
            Price = service.Price,
            DurationMinutes = service.DurationMinutes,
            Explanation = explanation
        };

        return new ChatAssistantResponse
        {
            Content =
                $"I recommend {service.Name}. {explanation} " +
                $"Price: {service.Price:0.00} KM. Duration: {service.DurationMinutes} minutes. " +
                $"Service ID: {service.Id}.",
            RecommendedService = recommended
        };
    }

    private static bool ContainsAny(string text, params string[] keywords)
    {
        return keywords.Any(keyword => text.Contains(keyword, StringComparison.OrdinalIgnoreCase));
    }
}
