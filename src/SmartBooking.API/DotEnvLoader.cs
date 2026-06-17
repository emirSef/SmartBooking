namespace SmartBooking.API;

internal static class DotEnvLoader
{
    private static readonly Dictionary<string, string> KeyMappings = new(StringComparer.OrdinalIgnoreCase)
    {
        ["JWT_SECRET_KEY"] = "Jwt__SecretKey",
        ["RABBITMQ_USER"] = "RabbitMq__UserName",
        ["RABBITMQ_PASSWORD"] = "RabbitMq__Password",
        ["STRIPE_SECRET_KEY"] = "Stripe__SecretKey",
        ["STRIPE_PUBLISHABLE_KEY"] = "Stripe__PublishableKey",
        ["STRIPE_WEBHOOK_SECRET"] = "Stripe__WebhookSecret",
        ["STRIPE_CURRENCY"] = "Stripe__Currency",
        ["STRIPE_DISPLAY_CURRENCY"] = "Stripe__DisplayCurrency",
        ["STRIPE_DISPLAY_TO_CHARGE_RATE"] = "Stripe__DisplayToChargeRate",
        ["BUSINESS_TIME_ZONE"] = "BusinessTimeZone",
    };

    public static void LoadFromRepositoryRoot()
    {
        var envPath = FindEnvFile();
        if (envPath is null)
        {
            return;
        }

        foreach (var rawLine in File.ReadAllLines(envPath))
        {
            var line = rawLine.Trim();
            if (line.Length == 0 || line.StartsWith('#'))
            {
                continue;
            }

            var separatorIndex = line.IndexOf('=');
            if (separatorIndex <= 0)
            {
                continue;
            }

            var key = line[..separatorIndex].Trim();
            var value = line[(separatorIndex + 1)..].Trim().Trim('"');
            if (key.Length == 0)
            {
                continue;
            }

            if (Environment.GetEnvironmentVariable(key) is null)
            {
                Environment.SetEnvironmentVariable(key, value);
            }

            if (KeyMappings.TryGetValue(key, out var mappedKey)
                && Environment.GetEnvironmentVariable(mappedKey) is null)
            {
                Environment.SetEnvironmentVariable(mappedKey, value);
            }
        }
    }

    private static string? FindEnvFile()
    {
        var directory = new DirectoryInfo(Directory.GetCurrentDirectory());

        while (directory is not null)
        {
            var candidate = Path.Combine(directory.FullName, ".env");
            if (File.Exists(candidate))
            {
                return candidate;
            }

            directory = directory.Parent;
        }

        return null;
    }
}
