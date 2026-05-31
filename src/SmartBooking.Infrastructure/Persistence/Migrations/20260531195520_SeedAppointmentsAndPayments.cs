using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace SmartBooking.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class SeedAppointmentsAndPayments : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "Appointments",
                columns: new[] { "Id", "AppointmentStatusId", "ApprovedAt", "ApprovedByUserId", "CancellationReason", "CancelledAt", "CancelledByUserId", "CreatedAt", "CustomerId", "EndAt", "Notes", "ServiceId", "StartAt", "TechnicianId", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("f0000001-0000-0000-0000-000000000001"), 2, null, null, null, null, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("11111111-1111-1111-1111-111111111102"), new DateTime(2026, 6, 18, 10, 0, 0, 0, DateTimeKind.Utc), "Seed confirmed appointment eligible for Stripe payment.", new Guid("c0000002-0000-0000-0000-000000000001"), new DateTime(2026, 6, 18, 9, 0, 0, 0, DateTimeKind.Utc), new Guid("d0000001-0000-0000-0000-000000000001"), null },
                    { new Guid("f0000002-0000-0000-0000-000000000001"), 2, null, null, null, null, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("11111111-1111-1111-1111-111111111102"), new DateTime(2026, 6, 20, 11, 30, 0, 0, DateTimeKind.Utc), "Seed confirmed appointment with unpaid payment record.", new Guid("c0000001-0000-0000-0000-000000000001"), new DateTime(2026, 6, 20, 11, 0, 0, 0, DateTimeKind.Utc), new Guid("d0000001-0000-0000-0000-000000000001"), null },
                    { new Guid("f0000003-0000-0000-0000-000000000001"), 4, null, null, null, null, null, new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("11111111-1111-1111-1111-111111111103"), new DateTime(2026, 5, 10, 15, 0, 0, 0, DateTimeKind.Utc), "Seed completed appointment with paid payment.", new Guid("c0000006-0000-0000-0000-000000000001"), new DateTime(2026, 5, 10, 14, 0, 0, 0, DateTimeKind.Utc), new Guid("d0000002-0000-0000-0000-000000000001"), null }
                });

            migrationBuilder.InsertData(
                table: "Payments",
                columns: new[] { "Id", "Amount", "AppointmentId", "CreatedAt", "Currency", "FailureReason", "PaidAt", "PaymentMethodId", "PaymentStatusId", "RefundReason", "RefundedAt", "TransactionReference", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("f1000001-0000-0000-0000-000000000001"), 30.00m, new Guid("f0000002-0000-0000-0000-000000000001"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "KM", null, null, 4, 1, null, null, null, null },
                    { new Guid("f1000002-0000-0000-0000-000000000001"), 35.00m, new Guid("f0000003-0000-0000-0000-000000000001"), new DateTime(2026, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "KM", null, new DateTime(2026, 5, 10, 15, 5, 0, 0, DateTimeKind.Utc), 4, 2, null, null, "pi_seed_paid_payment_demo", null }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "Appointments",
                keyColumn: "Id",
                keyValue: new Guid("f0000001-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "Payments",
                keyColumn: "Id",
                keyValue: new Guid("f1000001-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "Payments",
                keyColumn: "Id",
                keyValue: new Guid("f1000002-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "Appointments",
                keyColumn: "Id",
                keyValue: new Guid("f0000002-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "Appointments",
                keyColumn: "Id",
                keyValue: new Guid("f0000003-0000-0000-0000-000000000001"));
        }
    }
}
