import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../models/appointment_models.dart';
import 'appointment_status_chip.dart';
import 'payment_status_chip.dart';

class AppointmentsTable extends StatelessWidget {
  const AppointmentsTable({
    super.key,
    required this.items,
    required this.selectedId,
    required this.isActionInProgress,
    required this.onView,
    required this.onConfirm,
    required this.onCancel,
    this.onAssignTechnician,
    this.onReschedule,
    this.footer,
  });

  final List<AppointmentListItem> items;
  final String? selectedId;
  final bool isActionInProgress;
  final ValueChanged<AppointmentListItem> onView;
  final ValueChanged<AppointmentListItem> onConfirm;
  final ValueChanged<AppointmentListItem> onCancel;
  final ValueChanged<AppointmentListItem>? onAssignTechnician;
  final ValueChanged<AppointmentListItem>? onReschedule;
  final Widget? footer;

  static const _rowHeight = 60.0;
  static const _cellHorizontalPadding = 12.0;
  static const _actionsColumnWidth = 104.0;
  static const _actionSlotSize = 32.0;
  static const _statusColumnWidth = 100.0;
  static const _paymentColumnWidth = 88.0;

  static String _formatDateTime(DateTime dateTime) {
    final date = DateFormat('MMM d, yyyy').format(dateTime.toLocal());
    final time = DateFormat('HH:mm').format(dateTime.toLocal());
    return '$date • $time';
  }

  Map<int, TableColumnWidth> _columnWidths() {
    return const {
      0: FlexColumnWidth(2.2),
      1: FlexColumnWidth(1.4),
      2: FlexColumnWidth(1.6),
      3: FlexColumnWidth(1.3),
      4: FixedColumnWidth(_statusColumnWidth),
      5: FixedColumnWidth(_paymentColumnWidth),
      6: FixedColumnWidth(_actionsColumnWidth),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: SectionHeader(
              title: 'Appointments',
              subtitle: 'Select a row to view details and manage bookings',
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tableWidth = constraints.maxWidth;

                return Scrollbar(
                  thumbVisibility: items.length > 8,
                  child: SingleChildScrollView(
                    primary: false,
                    child: SizedBox(
                      width: tableWidth,
                      child: Table(
                        columnWidths: _columnWidths(),
                        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                        border: const TableBorder(
                          horizontalInside: BorderSide(color: AppTheme.borderLight),
                        ),
                        children: [
                          _buildHeaderRow(context),
                          ...items.map((item) => _buildDataRow(context, item)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (footer != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }

  TableRow _buildHeaderRow(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: AppTheme.textMuted,
        );

    Widget headerCell(String label, {bool centered = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _cellHorizontalPadding,
          vertical: 12,
        ),
        child: Align(
          alignment: centered ? Alignment.center : Alignment.centerLeft,
          child: Text(label, style: style),
        ),
      );
    }

    return TableRow(
      decoration: const BoxDecoration(color: AppTheme.tableHeader),
      children: [
        headerCell('Customer'),
        headerCell('Service Type'),
        headerCell('Date & Time'),
        headerCell('Technician'),
        headerCell('Status'),
        headerCell('Payment'),
        headerCell('Actions', centered: true),
      ],
    );
  }

  TableRow _buildDataRow(BuildContext context, AppointmentListItem item) {
    final selected = item.id == selectedId;

    Widget dataCell(
      Widget child, {
      VoidCallback? onTap,
      bool clipContent = false,
    }) {
      Widget content = SizedBox(width: double.infinity, child: child);
      if (clipContent) {
        content = ClipRect(child: content);
      }

      return SizedBox(
        height: _rowHeight,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isActionInProgress ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _cellHorizontalPadding,
                vertical: 10,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: content,
              ),
            ),
          ),
        ),
      );
    }

    void openDetails() => onView(item);

    return TableRow(
      decoration: BoxDecoration(
        color: selected ? AppTheme.primaryBlue.withValues(alpha: 0.08) : null,
      ),
      children: [
        dataCell(
          SizedBox(width: double.infinity, child: _CustomerCell(item: item)),
          onTap: openDetails,
        ),
        dataCell(_TableCellText(item.serviceName), onTap: openDetails),
        dataCell(_TableCellText(_formatDateTime(item.startAt)), onTap: openDetails),
        dataCell(
          _TableCellText(item.technicianName ?? 'No technician assigned'),
          onTap: openDetails,
        ),
        dataCell(
          AppointmentStatusChip(
            statusId: item.appointmentStatusId,
            label: item.appointmentStatusName,
          ),
          onTap: openDetails,
          clipContent: true,
        ),
        dataCell(
          PaymentStatusChip(statusName: item.paymentStatusName),
          onTap: openDetails,
          clipContent: true,
        ),
        TableCell(
          verticalAlignment: TableCellVerticalAlignment.middle,
          child: SizedBox(
            height: _rowHeight,
            child: ClipRect(
              child: Center(
                child: _AppointmentRowActions(
                  item: item,
                  isActionInProgress: isActionInProgress,
                  onView: onView,
                  onConfirm: onConfirm,
                  onCancel: onCancel,
                  onAssignTechnician: onAssignTechnician,
                  onReschedule: onReschedule,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TableCellText extends StatelessWidget {
  const _TableCellText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
    );
  }
}

class _CustomerCell extends StatelessWidget {
  const _CustomerCell({required this.item});

  final AppointmentListItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CustomerAvatar(name: item.customerName),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              Text(
                item.customerEmail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomerAvatar extends StatelessWidget {
  const _CustomerAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _initials(name),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class _AppointmentRowActions extends StatelessWidget {
  const _AppointmentRowActions({
    required this.item,
    required this.isActionInProgress,
    required this.onView,
    required this.onConfirm,
    required this.onCancel,
    this.onAssignTechnician,
    this.onReschedule,
  });

  final AppointmentListItem item;
  final bool isActionInProgress;
  final ValueChanged<AppointmentListItem> onView;
  final ValueChanged<AppointmentListItem> onConfirm;
  final ValueChanged<AppointmentListItem> onCancel;
  final ValueChanged<AppointmentListItem>? onAssignTechnician;
  final ValueChanged<AppointmentListItem>? onReschedule;

  bool get _isTerminal =>
      item.appointmentStatusId == AppointmentStatuses.completed ||
      item.appointmentStatusId == AppointmentStatuses.cancelled;

  List<PopupMenuEntry<String>> _overflowMenuItems({required bool includeCancel}) {
    final entries = <PopupMenuEntry<String>>[];

    if (includeCancel && item.canCancel) {
      entries.add(
        const PopupMenuItem(value: 'cancel', child: Text('Cancel Appointment')),
      );
    }
    if (item.canAssignTechnician && onAssignTechnician != null) {
      entries.add(
        const PopupMenuItem(value: 'assign', child: Text('Change Technician')),
      );
    }
    if (!_isTerminal && onReschedule != null) {
      entries.add(
        const PopupMenuItem(value: 'reschedule', child: Text('Reschedule')),
      );
    }

    return entries;
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'assign':
        onAssignTechnician?.call(item);
      case 'reschedule':
        onReschedule?.call(item);
      case 'cancel':
        onCancel(item);
    }
  }

  Widget _compactActionRow(List<Widget?> slots) {
    assert(slots.length == 3);
    return SizedBox(
      width: AppointmentsTable._actionsColumnWidth,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final slot in slots) _actionSlot(slot),
        ],
      ),
    );
  }

  Widget _actionSlot(Widget? child) {
    return SizedBox(
      width: AppointmentsTable._actionSlotSize,
      height: AppointmentsTable._actionSlotSize,
      child: child ?? const SizedBox.shrink(),
    );
  }

  Widget _viewButton() {
    return _TableActionButton(
      tooltip: 'View details',
      icon: Icons.visibility_outlined,
      color: AppTheme.textSecondary,
      onPressed: isActionInProgress ? null : () => onView(item),
    );
  }

  Widget _confirmButton() {
    return _TableActionButton(
      tooltip: 'Confirm appointment',
      icon: Icons.check_circle_outline,
      color: AppTheme.primaryBlue,
      onPressed: isActionInProgress ? null : () => onConfirm(item),
    );
  }

  Widget _cancelButton() {
    return _TableActionButton(
      tooltip: 'Cancel appointment',
      icon: Icons.cancel_outlined,
      color: AppTheme.danger,
      onPressed: isActionInProgress ? null : () => onCancel(item),
    );
  }

  Widget _moreMenuButton(List<PopupMenuEntry<String>> menuItems) {
    return Tooltip(
      message: 'More actions',
      child: PopupMenuButton<String>(
        enabled: !isActionInProgress,
        padding: EdgeInsets.zero,
        offset: const Offset(0, 32),
        constraints: const BoxConstraints(
          maxWidth: AppointmentsTable._actionSlotSize,
          maxHeight: AppointmentsTable._actionSlotSize,
          minWidth: AppointmentsTable._actionSlotSize,
          minHeight: AppointmentsTable._actionSlotSize,
        ),
        iconSize: 18,
        splashRadius: 16,
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppointmentsTable._actionSlotSize,
            AppointmentsTable._actionSlotSize,
          ),
          maximumSize: const Size(
            AppointmentsTable._actionSlotSize,
            AppointmentsTable._actionSlotSize,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        ),
        icon: Icon(
          Icons.more_horiz_rounded,
          size: 18,
          color: isActionInProgress ? AppTheme.textHint : AppTheme.textSecondary,
        ),
        onSelected: _handleMenuAction,
        itemBuilder: (context) => menuItems,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = _viewButton();

    if (item.canConfirm) {
      final overflowMenu = _overflowMenuItems(includeCancel: false);
      if (overflowMenu.isEmpty) {
        return _compactActionRow([
          view,
          _confirmButton(),
          item.canCancel ? _cancelButton() : null,
        ]);
      }

      return _compactActionRow([
        view,
        _confirmButton(),
        _moreMenuButton([
          if (item.canCancel)
            const PopupMenuItem(value: 'cancel', child: Text('Cancel Appointment')),
          ...overflowMenu,
        ]),
      ]);
    }

    if (_isTerminal) {
      return _compactActionRow([view, null, null]);
    }

    final overflowMenu = _overflowMenuItems(includeCancel: true);
    final inlineCancel = item.canCancel;
    final menuWithoutCancel = _overflowMenuItems(includeCancel: false);

    if (inlineCancel && menuWithoutCancel.isEmpty) {
      return _compactActionRow([view, _cancelButton(), null]);
    }

    if (inlineCancel && menuWithoutCancel.isNotEmpty) {
      return _compactActionRow([
        view,
        _cancelButton(),
        _moreMenuButton(menuWithoutCancel),
      ]);
    }

    if (overflowMenu.isNotEmpty) {
      return _compactActionRow([view, null, _moreMenuButton(overflowMenu)]);
    }

    return _compactActionRow([view, null, null]);
  }
}

class _TableActionButton extends StatelessWidget {
  const _TableActionButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        color: color,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(
          minWidth: AppointmentsTable._actionSlotSize,
          minHeight: AppointmentsTable._actionSlotSize,
          maxWidth: AppointmentsTable._actionSlotSize,
          maxHeight: AppointmentsTable._actionSlotSize,
        ),
        padding: EdgeInsets.zero,
        splashRadius: 16,
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppointmentsTable._actionSlotSize,
            AppointmentsTable._actionSlotSize,
          ),
          maximumSize: const Size(
            AppointmentsTable._actionSlotSize,
            AppointmentsTable._actionSlotSize,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
