using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.Infrastructure.Reporting;

public class PdfReportGenerator : IPdfReportGenerator
{
    static PdfReportGenerator()
    {
        QuestPDF.Settings.License = LicenseType.Community;
    }

    public byte[] GenerateAppointmentsReport(AppointmentsReportDto report)
    {
        return Document.Create(document =>
        {
            document.Page(page =>
            {
                page.Margin(40);
                page.DefaultTextStyle(x => x.FontSize(10));

                page.Header().Column(column =>
                {
                    column.Item().Text("Appointments Report").FontSize(18).Bold();
                    column.Item().Text($"Generated: {report.GeneratedAt:yyyy-MM-dd HH:mm} UTC");
                    column.Item().Text(FormatDateRange(report.DateFrom, report.DateTo));
                    column.Item().PaddingBottom(10);
                });

                page.Content().Column(column =>
                {
                    column.Item().Table(table =>
                    {
                        table.ColumnsDefinition(columns =>
                        {
                            columns.RelativeColumn(2);
                            columns.RelativeColumn(2);
                            columns.RelativeColumn(2);
                            columns.RelativeColumn(1.5f);
                            columns.RelativeColumn(1.5f);
                            columns.RelativeColumn(1);
                            columns.RelativeColumn(1);
                        });

                        table.Header(header =>
                        {
                            header.Cell().Element(CellStyle).Text("Customer").Bold();
                            header.Cell().Element(CellStyle).Text("Service").Bold();
                            header.Cell().Element(CellStyle).Text("Technician").Bold();
                            header.Cell().Element(CellStyle).Text("Status").Bold();
                            header.Cell().Element(CellStyle).Text("Start").Bold();
                            header.Cell().Element(CellStyle).Text("Amount").Bold();
                            header.Cell().Element(CellStyle).Text("Payment").Bold();
                        });

                        foreach (var row in report.Items)
                        {
                            table.Cell().Element(CellStyle).Text(row.CustomerName);
                            table.Cell().Element(CellStyle).Text(row.ServiceName);
                            table.Cell().Element(CellStyle).Text(row.TechnicianName ?? "-");
                            table.Cell().Element(CellStyle).Text(row.StatusName);
                            table.Cell().Element(CellStyle).Text(row.StartAt.ToString("yyyy-MM-dd HH:mm"));
                            table.Cell().Element(CellStyle).Text(row.PaymentAmount?.ToString("N2") ?? "-");
                            table.Cell().Element(CellStyle).Text(row.PaymentStatusName ?? "-");
                        }
                    });

                    column.Item().PaddingTop(15).Text($"Total appointments: {report.TotalAppointments}").Bold();
                });

                page.Footer().AlignCenter().Text(text =>
                {
                    text.Span("Page ");
                    text.CurrentPageNumber();
                    text.Span(" of ");
                    text.TotalPages();
                });
            });
        }).GeneratePdf();
    }

    public byte[] GenerateRevenueReport(RevenueReportDto report)
    {
        return Document.Create(document =>
        {
            document.Page(page =>
            {
                page.Margin(40);
                page.DefaultTextStyle(x => x.FontSize(10));

                page.Header().Column(column =>
                {
                    column.Item().Text("Revenue Report").FontSize(18).Bold();
                    column.Item().Text($"Generated: {report.GeneratedAt:yyyy-MM-dd HH:mm} UTC");
                    column.Item().Text(FormatDateRange(report.DateFrom, report.DateTo));
                    column.Item().PaddingBottom(10);
                });

                page.Content().Column(column =>
                {
                    column.Item().Table(table =>
                    {
                        table.ColumnsDefinition(columns =>
                        {
                            columns.RelativeColumn(2);
                            columns.RelativeColumn(2);
                            columns.RelativeColumn(1);
                            columns.RelativeColumn(1);
                            columns.RelativeColumn(1.5f);
                            columns.RelativeColumn(1.5f);
                        });

                        table.Header(header =>
                        {
                            header.Cell().Element(CellStyle).Text("Service").Bold();
                            header.Cell().Element(CellStyle).Text("Customer").Bold();
                            header.Cell().Element(CellStyle).Text("Amount").Bold();
                            header.Cell().Element(CellStyle).Text("Currency").Bold();
                            header.Cell().Element(CellStyle).Text("Paid At").Bold();
                            header.Cell().Element(CellStyle).Text("Method").Bold();
                        });

                        foreach (var row in report.Items)
                        {
                            table.Cell().Element(CellStyle).Text(row.ServiceName);
                            table.Cell().Element(CellStyle).Text(row.CustomerName);
                            table.Cell().Element(CellStyle).Text(row.Amount.ToString("N2"));
                            table.Cell().Element(CellStyle).Text(row.Currency);
                            table.Cell().Element(CellStyle).Text(row.PaidAt?.ToString("yyyy-MM-dd HH:mm") ?? "-");
                            table.Cell().Element(CellStyle).Text(row.PaymentMethodName);
                        }
                    });

                    column.Item().PaddingTop(15).Column(summary =>
                    {
                        summary.Item().Text($"Total payments: {report.TotalPayments}").Bold();
                        summary.Item().Text($"Total revenue: {report.TotalRevenue:N2}").Bold();
                    });
                });

                page.Footer().AlignCenter().Text(text =>
                {
                    text.Span("Page ");
                    text.CurrentPageNumber();
                    text.Span(" of ");
                    text.TotalPages();
                });
            });
        }).GeneratePdf();
    }

    private static string FormatDateRange(DateTime? dateFrom, DateTime? dateTo)
    {
        if (dateFrom.HasValue && dateTo.HasValue)
        {
            return $"Date range: {dateFrom:yyyy-MM-dd} to {dateTo:yyyy-MM-dd}";
        }

        if (dateFrom.HasValue)
        {
            return $"Date from: {dateFrom:yyyy-MM-dd}";
        }

        if (dateTo.HasValue)
        {
            return $"Date to: {dateTo:yyyy-MM-dd}";
        }

        return "Date range: All dates";
    }

    private static IContainer CellStyle(IContainer container)
    {
        return container.BorderBottom(1).BorderColor(Colors.Grey.Lighten2).PaddingVertical(4).PaddingHorizontal(2);
    }
}
