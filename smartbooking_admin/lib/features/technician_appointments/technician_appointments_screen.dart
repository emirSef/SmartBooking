import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/status_views.dart';
import '../appointments/models/appointment_models.dart';
import '../appointments/widgets/appointment_status_chip.dart';
import '../appointments/widgets/payment_status_chip.dart';
import 'providers/technician_appointments_provider.dart';

class TechnicianAppointmentsScreen extends ConsumerStatefulWidget {
  const TechnicianAppointmentsScreen({super.key});

  @override
  ConsumerState<TechnicianAppointmentsScreen> createState() =>
      _TechnicianAppointmentsScreenState();
}

class _TechnicianAppointmentsScreenState
    extends ConsumerState<TechnicianAppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(technicianAppointmentsProvider.notifier).loadAppointments(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TechnicianAppointmentsState>(technicianAppointmentsProvider, (previous, next) {
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.successMessage!)),
        );
      }
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    });

    final state = ref.watch(technicianAppointmentsProvider);
    final notifier = ref.read(technicianAppointmentsProvider.notifier);

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilterBar(
            selected: state.filter,
            onSelected: (filter) => notifier.loadAppointments(filter: filter),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _buildBody(state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    TechnicianAppointmentsState state,
    TechnicianAppointmentsNotifier notifier,
  ) {
    if (state.isLoading && state.page == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null && state.page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.loadAppointments(),
      );
    }

    if (state.items.isEmpty) {
      return EmptyStateView(
        icon: Icons.event_busy_outlined,
        title: 'No appointments found',
        message:
            'You have no ${state.filter.label.toLowerCase()} appointments assigned to you.',
        action: FilledButton.icon(
          onPressed: () => notifier.loadAppointments(),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Refresh'),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isLoading)
            const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _TechnicianAppointmentsTable(
              items: state.items,
              actionAppointmentId: state.actionAppointmentId,
              isActionInProgress: state.isActionInProgress,
              onStart: notifier.startAppointment,
              onComplete: notifier.completeAppointment,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.onSelected,
  });

  final TechnicianAppointmentFilter selected;
  final ValueChanged<TechnicianAppointmentFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TechnicianAppointmentFilter.values.map((filter) {
        final isSelected = filter == selected;
        return FilterChip(
          label: Text(filter.label),
          selected: isSelected,
          onSelected: (_) => onSelected(filter),
          selectedColor: AppTheme.infoBg,
          checkmarkColor: AppTheme.primaryBlue,
        );
      }).toList(),
    );
  }
}

class _TechnicianAppointmentsTable extends StatelessWidget {
  const _TechnicianAppointmentsTable({
    required this.items,
    required this.actionAppointmentId,
    required this.isActionInProgress,
    required this.onStart,
    required this.onComplete,
  });

  final List<AppointmentListItem> items;
  final String? actionAppointmentId;
  final bool isActionInProgress;
  final ValueChanged<String> onStart;
  final ValueChanged<String> onComplete;

  static String _formatDateTime(DateTime dateTime) {
    final date = DateFormat('MMM d, yyyy').format(dateTime.toLocal());
    final time = DateFormat('HH:mm').format(dateTime.toLocal());
    return '$date • $time';
  }

  @override
  Widget build(BuildContext context) {
    final tableTheme = Theme.of(context).dataTableTheme.copyWith(
          dataRowMinHeight: 64,
          dataRowMaxHeight: 72,
          headingRowHeight: 44,
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: AppTheme.textMuted,
          ),
          dataTextStyle: const TextStyle(
            fontSize: 13,
            color: AppTheme.textPrimary,
          ),
          dividerThickness: 1,
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.sizeOf(context).width - (AppTheme.pagePadding * 2) - AppTheme.sidebarWidth,
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dataTableTheme: tableTheme),
          child: DataTable(
            showCheckboxColumn: false,
            headingRowColor: WidgetStateProperty.all(AppTheme.tableHeader),
            columns: const [
              DataColumn(label: Text('Customer')),
              DataColumn(label: Text('Service')),
              DataColumn(label: Text('Date & Time')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Payment')),
              DataColumn(label: Text('Notes')),
              DataColumn(label: Text('Actions')),
            ],
            rows: items.map((item) {
              final isRowBusy = isActionInProgress && actionAppointmentId == item.id;
              return DataRow(
                cells: [
                  DataCell(Text(item.customerName)),
                  DataCell(Text(item.serviceName)),
                  DataCell(Text(_formatDateTime(item.startAt))),
                  DataCell(
                    AppointmentStatusChip(
                      statusId: item.appointmentStatusId,
                      label: item.appointmentStatusName,
                    ),
                  ),
                  DataCell(
                    PaymentStatusChip(statusName: item.paymentStatusName),
                  ),
                  DataCell(
                    Text(
                      item.notes?.trim().isNotEmpty == true ? item.notes!.trim() : '—',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DataCell(_buildActions(item, isRowBusy)),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(AppointmentListItem item, bool isRowBusy) {
    if (item.appointmentStatusId == AppointmentStatuses.confirmed ||
        item.appointmentStatusName == 'Confirmed') {
      return FilledButton.icon(
        onPressed: isRowBusy ? null : () => onStart(item.id),
        icon: isRowBusy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.play_arrow_rounded, size: 18),
        label: const Text('Start'),
      );
    }

    if (item.appointmentStatusId == AppointmentStatuses.inProgress ||
        item.appointmentStatusName == 'InProgress') {
      return FilledButton.icon(
        onPressed: isRowBusy ? null : () => onComplete(item.id),
        style: FilledButton.styleFrom(
          backgroundColor: AppTheme.success,
        ),
        icon: isRowBusy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.check_circle_outline, size: 18),
        label: const Text('Complete'),
      );
    }

    return Text(
      item.appointmentStatusId == AppointmentStatuses.completed
          ? 'Completed'
          : item.appointmentStatusId == AppointmentStatuses.cancelled
              ? 'Cancelled'
              : '—',
      style: const TextStyle(color: AppTheme.textMuted),
    );
  }
}
