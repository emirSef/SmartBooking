namespace SmartBooking.Application.Settings;

public class BusinessTimeZoneSettings
{
    public const string SectionName = "BusinessTimeZone";

    /// <summary>IANA or Windows timezone id for business operations (default: Europe/Sarajevo).</summary>
    public string Id { get; set; } = "Europe/Sarajevo";
}
