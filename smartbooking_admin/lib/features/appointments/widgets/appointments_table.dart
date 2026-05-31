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
    this.footer,
  });

  final List<AppointmentListItem> items;
  final String? selectedId;
  final bool isActionInProgress;
  final ValueChanged<AppointmentListItem> onView;
  final ValueChanged<AppointmentListItem> onConfirm;
  final ValueChanged<AppointmentListItem> onCancel;
  final Widget? footer;

  static const _rowHeight = 60.0;
  static const _headerHeight = 44.0;

  static String _formatDateTime(DateTime dateTime) {
    final date = DateFormat('MMM d, yyyy').format(dateTime.toLocal());
    final time = DateFormat('HH:mm').format(dateTime.toLocal());
    return '$date • $time';
  }

  @override
  Widget build(BuildContext context) {
    final tableTheme = Theme.of(context).dataTableTheme.copyWith(
          dataRowMinHeight: _rowHeight,
          dataRowMaxHeight: _rowHeight,
          headingRowHeight: _headerHeight,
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
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderLight),
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final hasBoundedWidth = availableWidth.isFinite && availableWidth > 0;
        const minWidth = 980.0;
        final tableWidth = hasBoundedWidth
            ? (availableWidth >= minWidth ? availableWidth : minWidth)
            : minWidth;
        final enableHorizontalScroll =
            hasBoundedWidth && tableWidth > availableWidth + 0.5;
        final columnSpacing = _resolveColumnSpacing(tableWidth, 7);

        Widget tableContent = SizedBox(
          width: tableWidth,
          child: Theme(
            data: Theme.of(context).copyWith(dataTableTheme: tableTheme),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStateProperty.all(AppTheme.tableHeader),
              columnSpacing: columnSpacing,
              horizontalMargin: 20,
              columns: const [
                DataColumn(label: Text('Customer')),
                DataColumn(label: Text('Service Type')),
                DataColumn(label: Text('Date & Time')),
                DataColumn(label: Text('Technician')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Payment')),
                DataColumn(label: Text('Actions')),
              ],
              rows: items.map((item) {
                final selected = item.id == selectedId;

                return DataRow(
                  selected: selected,
                  onSelectChanged: isActionInProgress
                      ? null
                      : (_) => onView(item),
                  color: WidgetStateProperty.resolveWith((states) {
                    if (selected) {
                      return AppTheme.primaryBlue.withValues(alpha: 0.08);
                    }
                    return null;
                  }),
                  cells: [
                    DataCell(_CustomerCell(item: item)),
                    DataCell(_TableCellText(item.serviceName)),
                    DataCell(_TableCellText(_formatDateTime(item.startAt))),
                    DataCell(
                      _TableCellText(item.technicianName ?? 'Unassigned'),
                    ),
                    DataCell(
                      AppointmentStatusChip(
                        statusId: item.appointmentStatusId,
                        label: item.appointmentStatusName,
                      ),
                    ),
                    const DataCell(PaymentStatusChip(statusName: null)),
                    DataCell(
                      _AppointmentRowActions(
                        item: item,
                        isActionInProgress: isActionInProgress,
                        onView: onView,
                        onConfirm: onConfirm,
                        onCancel: onCancel,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );

        if (enableHorizontalScroll) {
          tableContent = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            primary: false,
            child: tableContent,
          );
        }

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
                child: Scrollbar(
                  thumbVisibility: items.length > 8,
                  child: SingleChildScrollView(
                    primary: false,
                    child: tableContent,
                  ),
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
      },
    );
  }

  double _resolveColumnSpacing(double tableWidth, int columnCount) {
    if (columnCount <= 1) {
      return 24;
    }
    final spread = (tableWidth - 320) / columnCount;
    return spread.clamp(20, 72);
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
      softWrap: false,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _CustomerCell extends StatelessWidget {
  const _CustomerCell({required this.item});

  final AppointmentListItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CustomerAvatar(name: item.customerName),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.customerName,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                item.customerEmail,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                ),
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
    final initials = _initials(name);

    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        initials,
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
  });

  final AppointmentListItem item;
  final bool isActionInProgress;
  final ValueChanged<AppointmentListItem> onView;
  final ValueChanged<AppointmentListItem> onConfirm;
  final ValueChanged<AppointmentListItem> onCancel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TableActionButton(
          tooltip: 'View details',
          icon: Icons.visibility_outlined,
          color: AppTheme.textSecondary,
          onPressed: isActionInProgress ? null : () => onView(item),
        ),
        if (item.canConfirm)
          _TableActionButton(
            tooltip: 'Confirm appointment',
            icon: Icons.check_circle_outline,
            color: AppTheme.primaryBlue,
            onPressed: isActionInProgress ? null : () => onConfirm(item),
          ),
        if (item.canCancel)
          _TableActionButton(
            tooltip: 'Cancel appointment',
            icon: Icons.cancel_outlined,
            color: AppTheme.danger,
            onPressed: isActionInProgress ? null : () => onCancel(item),
          ),
      ],
    );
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
        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
