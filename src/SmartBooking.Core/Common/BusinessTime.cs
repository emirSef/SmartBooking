namespace SmartBooking.Core.Common;

/// <summary>
/// Single timezone rule for the whole system:
/// - All appointment timestamps are STORED and COMPARED in UTC.
/// - Whenever a business-local wall-clock value is needed (technician availability
///   windows, daily reports, user-facing message formatting), UTC values are
///   explicitly converted to the business timezone (Europe/Sarajevo) first.
/// </summary>
public static class BusinessTime
{
    private static readonly object Sync = new();
    private static TimeZoneInfo _zone = ResolveZone("Europe/Sarajevo");

    public static TimeZoneInfo TimeZone
    {
        get
        {
            lock (Sync)
            {
                return _zone;
            }
        }
    }

    public static string TimeZoneId => TimeZone.Id;

    /// <summary>Configures the business timezone (called at application startup).</summary>
    public static void Configure(string? timeZoneId)
    {
        if (string.IsNullOrWhiteSpace(timeZoneId))
        {
            return;
        }

        lock (Sync)
        {
            _zone = ResolveZone(timeZoneId.Trim());
        }
    }

    /// <summary>Converts a UTC instant to business-local wall-clock time.</summary>
    public static DateTime ToBusinessTime(DateTime utc)
    {
        return TimeZoneInfo.ConvertTimeFromUtc(EnsureUtc(utc), TimeZone);
    }

    /// <summary>Converts a business-local wall-clock time to a UTC instant.</summary>
    public static DateTime ToUtc(DateTime businessLocal)
    {
        var unspecified = DateTime.SpecifyKind(businessLocal, DateTimeKind.Unspecified);
        return TimeZoneInfo.ConvertTimeToUtc(unspecified, TimeZone);
    }

    /// <summary>Returns the business-local calendar date for a UTC instant.</summary>
    public static DateOnly GetBusinessLocalDate(DateTime utc)
    {
        return DateOnly.FromDateTime(ToBusinessTime(utc));
    }

    /// <summary>UTC window for a business-local calendar day: [start, end).</summary>
    public static (DateTime StartUtc, DateTime EndUtcExclusive) GetBusinessDayUtcRange(DateOnly date)
    {
        var startUtc = ToUtc(date.ToDateTime(TimeOnly.MinValue));
        var endUtcExclusive = ToUtc(date.AddDays(1).ToDateTime(TimeOnly.MinValue));
        return (startUtc, endUtcExclusive);
    }

    /// <summary>
    /// Converts a client calendar date (business-local) to inclusive UTC lower bound.
    /// </summary>
    public static DateTime? ToInclusiveUtcStart(DateTime? businessCalendarDateTime)
    {
        if (!businessCalendarDateTime.HasValue)
        {
            return null;
        }

        var date = DateOnly.FromDateTime(businessCalendarDateTime.Value);
        return ToUtc(date.ToDateTime(TimeOnly.MinValue));
    }

    /// <summary>
    /// Converts a client calendar date (business-local) to exclusive UTC upper bound.
    /// </summary>
    public static DateTime? ToExclusiveUtcEnd(DateTime? businessCalendarDateTime)
    {
        if (!businessCalendarDateTime.HasValue)
        {
            return null;
        }

        var date = DateOnly.FromDateTime(businessCalendarDateTime.Value);
        return ToUtc(date.AddDays(1).ToDateTime(TimeOnly.MinValue));
    }

    private static DateTime EnsureUtc(DateTime value)
    {
        return value.Kind switch
        {
            DateTimeKind.Utc => value,
            DateTimeKind.Local => value.ToUniversalTime(),
            _ => DateTime.SpecifyKind(value, DateTimeKind.Utc)
        };
    }

    private static TimeZoneInfo ResolveZone(string preferredId)
    {
        foreach (var id in new[] { preferredId, "Europe/Sarajevo", "Central European Standard Time" })
        {
            if (string.IsNullOrWhiteSpace(id))
            {
                continue;
            }

            try
            {
                return TimeZoneInfo.FindSystemTimeZoneById(id);
            }
            catch (TimeZoneNotFoundException)
            {
            }
            catch (InvalidTimeZoneException)
            {
            }
        }

        return TimeZoneInfo.Utc;
    }
}
