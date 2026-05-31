import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/desktop_date_range_filter.dart';
import '../../../shared/widgets/desktop_filter_popover.dart';
import '../../appointments/models/appointment_models.dart';
import '../models/report_models.dart';

class ReportsFilters extends StatelessWidget {
  const ReportsFilters({
    super.key,
    required this.filter,
    required this.services,
    required this.technicians,
    required this.activeReportType,
    required this.onFilterChanged,
    required this.onReportTypeChanged,
    required this.onClear,
  });

  final ReportsFilter filter;
  final List<ServiceFilterOption> services;
  final List<TechnicianFilterOption> technicians;
  final ReportType? activeReportType;
  final ValueChanged<ReportsFilter> onFilterChanged;
  final ValueChanged<ReportType?> onReportTypeChanged;
  final VoidCallback onClear;

  String? _serviceLabel() {
    if (filter.serviceId == null) {
      return null;
    }
    for (final service in services) {
      if (service.id == filter.serviceId) {
        return service.name;
      }
    }
    return null;
  }

  String? _statusLabel() {
    final statusId = filter.statusId;
    if (statusId == null) {
      return null;
    }
    return AppointmentStatuses.labels[statusId];
  }

  String? _technicianLabel() {
    if (filter.technicianId == null) {
      return null;
    }
    for (final technician in technicians) {
      if (technician.id == filter.technicianId) {
        return technician.name;
      }
    }
    return null;
  }

  String? _reportTypeLabel() {
    return activeReportType?.filterLabel;
  }

  void _applyDateSelection(DateRangeFilterSelection result) {
    if (result.clear) {
      onFilterChanged(
        filter.copyWith(clearDateFrom: true, clearDateTo: true),
      );
      return;
    }

    onFilterChanged(
      filter.copyWith(
        dateFrom: result.dateFrom,
        dateTo: result.dateTo,
        clearDateFrom: result.dateFrom == null,
        clearDateTo: result.dateTo == null,
      ),
    );
  }

  List<FilterPopoverOption<ReportType?>> get _reportTypeOptions => [
        const FilterPopoverOption<ReportType?>(
          label: 'All Types',
          value: null,
        ),
        ...ReportType.values.map(
          (type) => FilterPopoverOption<ReportType?>(
            value: type,
            label: type.filterLabel,
          ),
        ),
      ];

  List<FilterPopoverOption<int?>> get _statusOptions => [
        const FilterPopoverOption<int?>(
          label: 'All',
          value: null,
        ),
        ...AppointmentStatuses.labels.entries.map(
          (entry) => FilterPopoverOption<int?>(
            value: entry.key,
            label: entry.value,
          ),
        ),
      ];

  List<FilterPopoverOption<String?>> get _serviceOptions => [
        const FilterPopoverOption<String?>(
          label: 'All',
          value: null,
        ),
        ...services.map(
          (service) => FilterPopoverOption<String?>(
            value: service.id,
            label: service.name,
          ),
        ),
      ];

  List<FilterPopoverOption<String?>> get _technicianOptions => [
        const FilterPopoverOption<String?>(
          label: 'All',
          value: null,
        ),
        ...technicians.map(
          (technician) => FilterPopoverOption<String?>(
            value: technician.id,
            label: technician.name,
          ),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final today = DesktopDateRangePresets.todayDate();
    final hasDateFilter = filter.dateFrom != null || filter.dateTo != null;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 980) {
            return _buildCompactRow(today, hasDateFilter);
          }
          return _buildWrappedLayout(today, hasDateFilter);
        },
      ),
    );
  }

  Widget _buildCompactRow(DateTime today, bool hasDateFilter) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        DesktopDateRangeFilterButton(
          dateFrom: filter.dateFrom,
          dateTo: filter.dateTo,
          emptySelectionLabel: 'Last 30 Days',
          menuItems: DesktopDateRangePresets.reportsItems(today),
          onSelected: _applyDateSelection,
        ),
        const SizedBox(width: 12),
        SizedBox(width: 190, child: _buildReportTypeFilter()),
        const SizedBox(width: 12),
        SizedBox(width: 150, child: _buildStatusFilter()),
        const SizedBox(width: 12),
        SizedBox(width: 170, child: _buildServiceFilter()),
        if (technicians.isNotEmpty) ...[
          const SizedBox(width: 12),
          SizedBox(width: 170, child: _buildTechnicianFilter()),
        ],
        const Spacer(),
        TextButton(
          onPressed: onClear,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildWrappedLayout(DateTime today, bool hasDateFilter) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DesktopDateRangeFilterButton(
          dateFrom: filter.dateFrom,
          dateTo: filter.dateTo,
          emptySelectionLabel: 'Last 30 Days',
          menuItems: DesktopDateRangePresets.reportsItems(today),
          onSelected: _applyDateSelection,
        ),
        SizedBox(width: 190, child: _buildReportTypeFilter()),
        SizedBox(width: 150, child: _buildStatusFilter()),
        SizedBox(width: 170, child: _buildServiceFilter()),
        if (technicians.isNotEmpty)
          SizedBox(width: 170, child: _buildTechnicianFilter()),
        TextButton(
          onPressed: onClear,
          style: TextButton.styleFrom(foregroundColor: AppTheme.primaryBlue),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildReportTypeFilter() {
    return DesktopFilterPopoverButton<ReportType?>(
      placeholder: 'Report Type',
      selectedLabel: _reportTypeLabel(),
      selectedValue: activeReportType,
      isActive: activeReportType != null,
      popoverTitle: 'Report Type',
      icon: Icons.assessment_outlined,
      popoverWidth: 260,
      options: _reportTypeOptions,
      onSelected: onReportTypeChanged,
    );
  }

  Widget _buildStatusFilter() {
    return DesktopFilterPopoverButton<int?>(
      placeholder: 'Status',
      selectedLabel: _statusLabel(),
      selectedValue: filter.statusId,
      isActive: filter.statusId != null,
      popoverTitle: 'Status',
      icon: Icons.flag_outlined,
      options: _statusOptions,
      onSelected: (value) => onFilterChanged(
        filter.copyWith(
          statusId: value,
          clearStatus: value == null,
        ),
      ),
    );
  }

  Widget _buildServiceFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Service',
      selectedLabel: _serviceLabel(),
      selectedValue: filter.serviceId,
      isActive: filter.serviceId != null,
      popoverTitle: 'Service',
      icon: Icons.handyman_outlined,
      popoverWidth: 260,
      options: _serviceOptions,
      onSelected: (value) => onFilterChanged(
        filter.copyWith(
          serviceId: value,
          clearService: value == null,
        ),
      ),
    );
  }

  Widget _buildTechnicianFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Technician',
      selectedLabel: _technicianLabel(),
      selectedValue: filter.technicianId,
      isActive: filter.technicianId != null,
      popoverTitle: 'Technician',
      icon: Icons.engineering_outlined,
      popoverWidth: 260,
      options: _technicianOptions,
      onSelected: (value) => onFilterChanged(
        filter.copyWith(
          technicianId: value,
          clearTechnician: value == null,
        ),
      ),
    );
  }
}
