namespace SmartBooking.Infrastructure.Persistence.Seed;

public static class SeedConstants
{
    public static readonly DateTime SeedDate = new(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);

    // Precomputed BCrypt hash for "Password123!" — do not compute at runtime in HasData.
    public const string DemoPasswordHash = "$2a$11$QOtBsqnYWF.aeKMkFDak6.xSWl.Ln6x4opnkRtbKVgJud6ZNnEwuW";

    public static readonly Guid CountryId = Guid.Parse("a0000000-0000-0000-0000-000000000001");
    public static readonly Guid CitySarajevoId = Guid.Parse("a0000001-0000-0000-0000-000000000001");
    public static readonly Guid CityMostarId = Guid.Parse("a0000002-0000-0000-0000-000000000001");
    public static readonly Guid CityTuzlaId = Guid.Parse("a0000003-0000-0000-0000-000000000001");

    public static readonly Guid CategoryDiagnosticsId = Guid.Parse("b0000001-0000-0000-0000-000000000001");
    public static readonly Guid CategoryRepairId = Guid.Parse("b0000002-0000-0000-0000-000000000001");
    public static readonly Guid CategoryHardwareId = Guid.Parse("b0000003-0000-0000-0000-000000000001");
    public static readonly Guid CategorySoftwareId = Guid.Parse("b0000004-0000-0000-0000-000000000001");
    public static readonly Guid CategoryNetworkId = Guid.Parse("b0000005-0000-0000-0000-000000000001");
    public static readonly Guid CategoryMaintenanceId = Guid.Parse("b0000006-0000-0000-0000-000000000001");

    public static readonly Guid ServicePcDiagnosticId = Guid.Parse("c0000001-0000-0000-0000-000000000001");
    public static readonly Guid ServiceComputerRepairId = Guid.Parse("c0000002-0000-0000-0000-000000000001");
    public static readonly Guid ServiceHardwareUpgradeId = Guid.Parse("c0000003-0000-0000-0000-000000000001");
    public static readonly Guid ServiceSoftwareInstallationId = Guid.Parse("c0000004-0000-0000-0000-000000000001");
    public static readonly Guid ServiceNetworkSetupId = Guid.Parse("c0000005-0000-0000-0000-000000000001");
    public static readonly Guid ServiceMaintenanceId = Guid.Parse("c0000006-0000-0000-0000-000000000001");

    public static readonly Guid AdminUserId = Guid.Parse("11111111-1111-1111-1111-111111111101");
    public static readonly Guid Customer1UserId = Guid.Parse("11111111-1111-1111-1111-111111111102");
    public static readonly Guid Customer2UserId = Guid.Parse("11111111-1111-1111-1111-111111111103");
    public static readonly Guid Tech1UserId = Guid.Parse("11111111-1111-1111-1111-111111111201");
    public static readonly Guid Tech2UserId = Guid.Parse("11111111-1111-1111-1111-111111111202");
    public static readonly Guid Tech3UserId = Guid.Parse("11111111-1111-1111-1111-111111111203");

    public static readonly Guid Technician1Id = Guid.Parse("d0000001-0000-0000-0000-000000000001");
    public static readonly Guid Technician2Id = Guid.Parse("d0000002-0000-0000-0000-000000000001");
    public static readonly Guid Technician3Id = Guid.Parse("d0000003-0000-0000-0000-000000000001");

    public static readonly Guid Tech1AvailabilityMonId = Guid.Parse("e0000001-0000-0000-0000-000000000001");
    public static readonly Guid Tech1AvailabilityTueId = Guid.Parse("e0000002-0000-0000-0000-000000000001");
    public static readonly Guid Tech1AvailabilityWedId = Guid.Parse("e0000003-0000-0000-0000-000000000001");
    public static readonly Guid Tech1AvailabilityThuId = Guid.Parse("e0000004-0000-0000-0000-000000000001");
    public static readonly Guid Tech1AvailabilityFriId = Guid.Parse("e0000005-0000-0000-0000-000000000001");

    public static readonly Guid Tech2AvailabilityMonId = Guid.Parse("e0000011-0000-0000-0000-000000000001");
    public static readonly Guid Tech2AvailabilityTueId = Guid.Parse("e0000012-0000-0000-0000-000000000001");
    public static readonly Guid Tech2AvailabilityWedId = Guid.Parse("e0000013-0000-0000-0000-000000000001");
    public static readonly Guid Tech2AvailabilityThuId = Guid.Parse("e0000014-0000-0000-0000-000000000001");
    public static readonly Guid Tech2AvailabilityFriId = Guid.Parse("e0000015-0000-0000-0000-000000000001");

    public static readonly Guid Tech3AvailabilityMonId = Guid.Parse("e0000021-0000-0000-0000-000000000001");
    public static readonly Guid Tech3AvailabilityTueId = Guid.Parse("e0000022-0000-0000-0000-000000000001");
    public static readonly Guid Tech3AvailabilityWedId = Guid.Parse("e0000023-0000-0000-0000-000000000001");
    public static readonly Guid Tech3AvailabilityThuId = Guid.Parse("e0000024-0000-0000-0000-000000000001");
    public static readonly Guid Tech3AvailabilityFriId = Guid.Parse("e0000025-0000-0000-0000-000000000001");

    public static readonly Guid AppointmentConfirmedUnpaidId = Guid.Parse("f0000001-0000-0000-0000-000000000001");
    public static readonly Guid AppointmentConfirmedWithPaymentId = Guid.Parse("f0000002-0000-0000-0000-000000000001");
    public static readonly Guid AppointmentCompletedPaidId = Guid.Parse("f0000003-0000-0000-0000-000000000001");

    public static readonly Guid PaymentUnpaidId = Guid.Parse("f1000001-0000-0000-0000-000000000001");
    public static readonly Guid PaymentPaidId = Guid.Parse("f1000002-0000-0000-0000-000000000001");

    public const int RoleAdminId = 1;
    public const int RoleCustomerId = 2;
    public const int RoleTechnicianId = 3;

    public static readonly TimeOnly WorkDayStart = new(9, 0);
    public static readonly TimeOnly WorkDayEnd = new(17, 0);
}
