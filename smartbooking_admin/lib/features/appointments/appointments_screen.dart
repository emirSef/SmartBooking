import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/status_views.dart';
import 'models/appointment_models.dart';
import 'providers/appointments_provider.dart';
import 'widgets/assign_technician_dialog.dart';
import 'widgets/appointment_details_panel.dart';
import 'widgets/appointment_insights_panel.dart';
import 'widgets/appointments_filters.dart';
import 'widgets/appointments_table.dart';
import 'widgets/cancel_appointment_dialog.dart';
import 'widgets/create_appointment_dialog.dart';
import 'widgets/refund_payment_dialog.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  static const _detailsPanelWidth = 380.0;

  String? _uiTechnicianFilter;
  String? _uiServiceFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(appointmentsProvider.notifier).loadAppointments(resetPage: true),
    );
  }

  void _showTodoSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openCreateDialog() async {
    final formData = await showCreateAppointmentDialog(
      context: context,
      repository: ref.read(appointmentsRepositoryProvider),
    );

    if (formData == null || !mounted) {
      return;
    }

    try {
      await ref.read(appointmentsProvider.notifier).createAppointment(formData);
    } catch (_) {
      // Error surfaced via snackbar listener.
    }
  }

  Future<void> _confirmAppointment(AppointmentListItem item) async {
    final result = await showConfirmAppointmentDialog(
      context: context,
      repository: ref.read(appointmentsRepositoryProvider),
      appointment: item,
    );

    if (result == null || !mounted) {
      return;
    }

    try {
      await ref.read(appointmentsProvider.notifier).confirmAppointment(
            item.id,
            technicianId: result.technicianId,
          );
    } catch (_) {}
  }

  Future<void> _assignTechnicianFromList(AppointmentListItem item) async {
    final result = await showTechnicianAssignmentDialog(
      context: context,
      repository: ref.read(appointmentsRepositoryProvider),
      appointment: item,
      currentTechnicianId: item.technicianId,
      title: item.hasTechnician ? 'Change Technician' : 'Assign Technician',
      confirmLabel: item.hasTechnician ? 'Save Technician' : 'Assign Technician',
      headerIcon:
          item.hasTechnician ? Icons.swap_horiz_rounded : Icons.person_add_alt_1_outlined,
      requireSelection: true,
    );

    if (result == null || !mounted) {
      return;
    }

    try {
      await ref.read(appointmentsProvider.notifier).assignTechnician(
            appointmentId: item.id,
            technicianId: result.technicianId,
          );
    } catch (_) {}
  }

  Future<void> _assignTechnician(AppointmentDetails details) async {
    final result = await showAssignTechnicianDialog(
      context: context,
      repository: ref.read(appointmentsRepositoryProvider),
      appointment: details,
      isChange: details.hasTechnician,
    );

    if (result == null || !mounted) {
      return;
    }

    try {
      await ref.read(appointmentsProvider.notifier).assignTechnician(
            appointmentId: details.id,
            technicianId: result.technicianId,
          );
    } catch (_) {}
  }

  Future<void> _cancelAppointment(AppointmentListItem item) async {
    final reason = await showCancelAppointmentDialog(context);
    if (reason != null && mounted) {
      await ref.read(appointmentsProvider.notifier).cancelAppointment(item.id, reason);
    }
  }

  Future<void> _refundPayment(AppointmentDetails details) async {
    final reason = await showRefundPaymentDialog(
      context: context,
      customerName: details.customerName,
      serviceName: details.serviceName,
      isStripePayment: details.isStripePayment,
    );

    if (reason == null || !mounted) {
      return;
    }

    try {
      await ref.read(appointmentsProvider.notifier).refundPayment(
            paymentId: details.paymentId!,
            useStripe: details.isStripePayment,
            reason: reason,
          );
    } catch (_) {}
  }

  List<AppointmentListItem> _filterItems(List<AppointmentListItem> items) {
    return items.where((item) {
      if (_uiTechnicianFilter != null &&
          item.technicianName != _uiTechnicianFilter) {
        return false;
      }
      if (_uiServiceFilter != null && item.serviceName != _uiServiceFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  List<String> _extractTechnicians(List<AppointmentListItem> items) {
    return items
        .map((item) => item.technicianName)
        .whereType<String>()
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> _extractServices(List<AppointmentListItem> items) {
    return items.map((item) => item.serviceName).toSet().toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppointmentsState>(appointmentsProvider, (previous, next) {
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: const Color(0xFF047857),
          ),
        );
        ref.read(appointmentsProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        ref.read(appointmentsProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(appointmentsProvider);
    final notifier = ref.read(appointmentsProvider.notifier);
    final page = state.page;
    final showDetails = state.selectedId != null;
    final allItems = page?.items ?? const [];
    final filteredItems = _filterItems(allItems);

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AppointmentsPageHeader(
            isActionInProgress: state.isActionInProgress,
            onCreate: _openCreateDialog,
          ),
          const SizedBox(height: 20),
          AppointmentsFilters(
            query: state.query,
            technicianOptions: _extractTechnicians(allItems),
            serviceOptions: _extractServices(allItems),
            selectedTechnician: _uiTechnicianFilter,
            selectedService: _uiServiceFilter,
            onTechnicianChanged: (value) {
              setState(() => _uiTechnicianFilter = value);
            },
            onServiceChanged: (value) {
              setState(() => _uiServiceFilter = value);
            },
            onApply: notifier.applyFilters,
            onClear: () {
              setState(() {
                _uiTechnicianFilter = null;
                _uiServiceFilter = null;
              });
              notifier.applyFilters(const AppointmentsQuery());
            },
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMainContent(
                    state,
                    notifier,
                    page,
                    filteredItems,
                  ),
                ),
                if (showDetails) ...[
                  const SizedBox(width: 20),
                  SizedBox(
                    width: _detailsPanelWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: AppointmentDetailsPanel(
                            details: state.selectedDetails,
                            isLoading: state.isLoadingDetails,
                            isActionInProgress: state.isActionInProgress,
                            onClose: notifier.closeDetails,
                            onConfirm: () {
                              final details = state.selectedDetails;
                              if (details != null) {
                                _confirmAppointment(details);
                              }
                            },
                            onAssignTechnician: () {
                              final details = state.selectedDetails;
                              if (details != null) {
                                _assignTechnician(details);
                              }
                            },
                            onCancel: () {
                              final details = state.selectedDetails;
                              if (details != null) {
                                _cancelAppointment(details);
                              }
                            },
                            onReschedule: () => _showTodoSnackBar(
                              'Reschedule is not implemented yet.',
                            ),
                            onMarkCompleted: () => _showTodoSnackBar(
                              'Mark as completed is not implemented yet.',
                            ),
                            onRefund: () {
                              final details = state.selectedDetails;
                              if (details != null && details.canRefundPayment) {
                                _refundPayment(details);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppointmentInsightsPanel(items: allItems),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    AppointmentsState state,
    AppointmentsNotifier notifier,
    PagedAppointments? page,
    List<AppointmentListItem> items,
  ) {
    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading appointments...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.loadAppointments(resetPage: true),
      );
    }

    if (page == null) {
      return const LoadingView();
    }

    if (page.items.isEmpty) {
      return const EmptyStateView(
        title: 'No appointments found',
        message: 'Try adjusting your filters or search criteria.',
        icon: Icons.event_busy_outlined,
      );
    }

    if (items.isEmpty) {
      return EmptyStateView(
        title: 'No matching appointments',
        message: 'Try changing technician or service filters on this page.',
        icon: Icons.filter_alt_outlined,
        action: TextButton(
          onPressed: () {
            setState(() {
              _uiTechnicianFilter = null;
              _uiServiceFilter = null;
            });
          },
          child: const Text('Clear local filters'),
        ),
      );
    }

    return Stack(
      children: [
        AppointmentsTable(
          items: items,
          selectedId: state.selectedId,
          isActionInProgress: state.isActionInProgress,
          onView: (item) => notifier.viewDetails(item.id),
          onConfirm: _confirmAppointment,
          onCancel: _cancelAppointment,
          onAssignTechnician: _assignTechnicianFromList,
          onReschedule: (_) => _showTodoSnackBar('Reschedule is not implemented yet.'),
          footer: _PaginationControls(
            page: page.page,
            pageSize: page.pageSize,
            totalPages: page.totalPages,
            totalCount: page.totalCount,
            onPrevious: page.page > 1
                ? () => notifier.goToPage(page.page - 1)
                : null,
            onNext: page.page < page.totalPages
                ? () => notifier.goToPage(page.page + 1)
                : null,
          ),
        ),
        if (state.isLoading)
          const Positioned(
            top: 12,
            right: 12,
            child: AppCard(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _AppointmentsPageHeader extends StatelessWidget {
  const _AppointmentsPageHeader({
    required this.isActionInProgress,
    required this.onCreate,
  });

  final bool isActionInProgress;
  final VoidCallback onCreate;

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
                'Appointments Management',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 32,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'View, filter and manage all service appointments.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 15,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: FilledButton(
            onPressed: isActionInProgress ? null : onCreate,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              minimumSize: const Size(0, 44),
            ),
            child: const Text('+ New Appointment'),
          ),
        ),
      ],
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final start = totalCount == 0 ? 0 : ((page - 1) * pageSize) + 1;
    final end = (page * pageSize).clamp(0, totalCount);

    return Row(
      children: [
        Text(
          totalCount == 0
              ? 'No appointments to display'
              : 'Showing $start to $end of $totalCount appointments',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
          label: const Text('Previous'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          label: const Text('Next'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }
}
