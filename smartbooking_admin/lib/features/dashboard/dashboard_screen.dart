import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatters/currency_formatter.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/status_views.dart';
import 'models/dashboard_models.dart';
import 'providers/dashboard_provider.dart';
import 'widgets/dashboard_charts.dart';
import 'widgets/dashboard_insights_panel.dart';
import 'widgets/dashboard_kpi_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dashboardProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);

    if (state.isLoading && state.data == null) {
      return const LoadingView(message: 'Loading dashboard...');
    }

    if (state.errorMessage != null && state.data == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => ref.read(dashboardProvider.notifier).load(),
      );
    }

    final data = state.data;
    if (data == null) {
      return const LoadingView();
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardProvider.notifier).load(),
      child: AdminPageLayout(
        scrollable: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DashboardPageHeader(),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 1180) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _KpiGrid(summary: data.summary),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: SmartInsightsPanel(
                          summary: data.summary,
                          topServices: data.topServices,
                          revenueByService: data.revenueByService,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _KpiGrid(summary: data.summary),
                    const SizedBox(height: 20),
                    SmartInsightsPanel(
                      summary: data.summary,
                      topServices: data.topServices,
                      revenueByService: data.revenueByService,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 980) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppointmentsChart(
                          items: data.appointmentsByDay,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: RevenueChart(
                          items: data.revenueByService,
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppointmentsChart(items: data.appointmentsByDay),
                    const SizedBox(height: 20),
                    RevenueChart(items: data.revenueByService),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            TopServicesList(items: data.topServices),
          ],
        ),
      ),
    );
  }
}

class _DashboardPageHeader extends StatelessWidget {
  const _DashboardPageHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard Overview',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 32,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome back. Here is your service performance today.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 15,
                    ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insights_outlined,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Live overview',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _kpiCardWidth(constraints.maxWidth);

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            SizedBox(
              width: cardWidth,
              child: DashboardKpiCard(
                label: 'Total Appointments',
                value: '${summary.totalAppointments}',
                helperText: '${summary.completedAppointments} completed',
                helperIcon: Icons.trending_up_rounded,
                helperColor: AppTheme.success,
                icon: Icons.event_available_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: DashboardKpiCard(
                label: 'Total Revenue',
                value: CurrencyFormatter.format(summary.totalRevenue),
                helperText: '${summary.paidAppointmentsCount} paid appointments',
                helperIcon: Icons.payments_outlined,
                helperColor: AppTheme.accentPurple,
                icon: Icons.payments_outlined,
                accentColor: AppTheme.accentPurple,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: DashboardKpiCard(
                label: 'Active Services',
                value: '${summary.activeServicesCount}',
                helperText: 'Available for booking',
                icon: Icons.handyman_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: DashboardKpiCard(
                label: 'Average Rating',
                value: summary.averageCustomerRating == null
                    ? 'N/A'
                    : summary.averageCustomerRating!.toStringAsFixed(1),
                helperText: summary.averageCustomerRating == null
                    ? 'No reviews yet'
                    : 'Customer satisfaction score',
                helperIcon: Icons.star_rounded,
                helperColor: const Color(0xFFF59E0B),
                icon: Icons.star_outline,
                accentColor: const Color(0xFFF59E0B),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: DashboardKpiCard(
                label: 'Active Technicians',
                value: '${summary.activeTechniciansCount}',
                helperText: 'Ready for assignments',
                helperIcon: Icons.engineering_outlined,
                helperColor: AppTheme.primaryBlue,
                icon: Icons.engineering_outlined,
                accentColor: AppTheme.success,
              ),
            ),
          ],
        );
      },
    );
  }

  double _kpiCardWidth(double maxWidth) {
    if (maxWidth >= 900) {
      return (maxWidth - 32) / 3;
    }
    if (maxWidth >= 640) {
      return (maxWidth - 16) / 2;
    }
    return maxWidth;
  }
}
