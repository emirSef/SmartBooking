import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/desktop_date_range_filter.dart';
import '../../../shared/widgets/desktop_filter_popover.dart';
import '../models/appointment_models.dart';

class AppointmentsFilters extends StatefulWidget {
  const AppointmentsFilters({
    super.key,
    required this.query,
    required this.onApply,
    required this.onClear,
    this.technicianOptions = const [],
    this.serviceOptions = const [],
    this.selectedTechnician,
    this.selectedService,
    this.onTechnicianChanged,
    this.onServiceChanged,
  });

  final AppointmentsQuery query;
  final ValueChanged<AppointmentsQuery> onApply;
  final VoidCallback onClear;
  final List<String> technicianOptions;
  final List<String> serviceOptions;
  final String? selectedTechnician;
  final String? selectedService;
  final ValueChanged<String?>? onTechnicianChanged;
  final ValueChanged<String?>? onServiceChanged;

  @override
  State<AppointmentsFilters> createState() => _AppointmentsFiltersState();
}

class _AppointmentsFiltersState extends State<AppointmentsFilters> {
  late final TextEditingController _searchController;

  static const _searchDecoration = InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    prefixIcon: Icon(Icons.search, size: 20),
    prefixIconConstraints: BoxConstraints(minWidth: 44, minHeight: 40),
    border: OutlineInputBorder(),
  );

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query.search);
  }

  @override
  void didUpdateWidget(covariant AppointmentsFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query.search != widget.query.search &&
        _searchController.text != widget.query.search) {
      _searchController.text = widget.query.search;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch() {
    widget.onApply(
      widget.query.copyWith(search: _searchController.text, page: 1),
    );
  }

  String? _statusLabel() {
    final statusId = widget.query.statusId;
    if (statusId == null) {
      return null;
    }
    return AppointmentStatuses.labels[statusId];
  }

  void _applyDateSelection(DateRangeFilterSelection result) {
    if (result.clear) {
      widget.onApply(
        widget.query.copyWith(clearDateFrom: true, clearDateTo: true, page: 1),
      );
      return;
    }

    widget.onApply(
      widget.query.copyWith(
        dateFrom: result.dateFrom,
        dateTo: result.dateTo,
        clearDateFrom: result.dateFrom == null,
        clearDateTo: result.dateTo == null,
        page: 1,
      ),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    widget.onTechnicianChanged?.call(null);
    widget.onServiceChanged?.call(null);
    widget.onClear();
  }

  List<FilterPopoverOption<int?>> get _statusOptions => [
        const FilterPopoverOption<int?>(
          label: 'All statuses',
          value: null,
        ),
        ...AppointmentStatuses.labels.entries.map(
          (entry) => FilterPopoverOption<int?>(
            value: entry.key,
            label: entry.value,
          ),
        ),
      ];

  List<FilterPopoverOption<String?>> get _technicianOptions => [
        const FilterPopoverOption<String?>(
          label: 'All technicians',
          value: null,
        ),
        ...widget.technicianOptions.map(
          (name) => FilterPopoverOption<String?>(
            value: name,
            label: name,
          ),
        ),
      ];

  List<FilterPopoverOption<String?>> get _serviceOptions => [
        const FilterPopoverOption<String?>(
          label: 'All services',
          value: null,
        ),
        ...widget.serviceOptions.map(
          (name) => FilterPopoverOption<String?>(
            value: name,
            label: name,
          ),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final hasDateFilter =
        widget.query.dateFrom != null || widget.query.dateTo != null;
    final hasStatusFilter = widget.query.statusId != null;
    final showTechnician = widget.technicianOptions.isNotEmpty;
    final showService = widget.serviceOptions.isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 980) {
            return _buildCompactRow(
              hasDateFilter: hasDateFilter,
              hasStatusFilter: hasStatusFilter,
              showTechnician: showTechnician,
              showService: showService,
            );
          }
          return _buildWrappedLayout(
            hasDateFilter: hasDateFilter,
            hasStatusFilter: hasStatusFilter,
            showTechnician: showTechnician,
            showService: showService,
          );
        },
      ),
    );
  }

  Widget _buildCompactRow({
    required bool hasDateFilter,
    required bool hasStatusFilter,
    required bool showTechnician,
    required bool showService,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: TextField(
            controller: _searchController,
            decoration: _searchDecoration.copyWith(
              hintText: 'Search customer, ID...',
            ),
            onSubmitted: (_) => _applySearch(),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 150, child: _buildStatusFilter(hasStatusFilter)),
        const SizedBox(width: 12),
        _buildDateRangeButton(),
        if (showTechnician) ...[
          const SizedBox(width: 12),
          SizedBox(width: 170, child: _buildTechnicianFilter()),
        ],
        if (showService) ...[
          const SizedBox(width: 12),
          SizedBox(width: 170, child: _buildServiceFilter()),
        ],
        const Spacer(),
        TextButton(
          onPressed: _resetFilters,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildWrappedLayout({
    required bool hasDateFilter,
    required bool hasStatusFilter,
    required bool showTechnician,
    required bool showService,
  }) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: TextField(
            controller: _searchController,
            decoration: _searchDecoration.copyWith(
              hintText: 'Search customer, ID...',
            ),
            onSubmitted: (_) => _applySearch(),
          ),
        ),
        SizedBox(width: 150, child: _buildStatusFilter(hasStatusFilter)),
        _buildDateRangeButton(),
        if (showTechnician) SizedBox(width: 170, child: _buildTechnicianFilter()),
        if (showService) SizedBox(width: 170, child: _buildServiceFilter()),
        TextButton(
          onPressed: _resetFilters,
          style: TextButton.styleFrom(foregroundColor: AppTheme.primaryBlue),
          child: const Text('Reset Filters'),
        ),
      ],
    );
  }

  Widget _buildStatusFilter(bool isActive) {
    return DesktopFilterPopoverButton<int?>(
      placeholder: 'Status',
      selectedLabel: _statusLabel(),
      selectedValue: widget.query.statusId,
      isActive: isActive,
      popoverTitle: 'Status',
      icon: Icons.flag_outlined,
      options: _statusOptions,
      onSelected: (value) => widget.onApply(
        widget.query.copyWith(
          statusId: value,
          clearStatus: value == null,
          page: 1,
        ),
      ),
    );
  }

  Widget _buildTechnicianFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Technician',
      selectedLabel: widget.selectedTechnician,
      selectedValue: widget.selectedTechnician,
      isActive: widget.selectedTechnician != null,
      popoverTitle: 'Technician',
      icon: Icons.engineering_outlined,
      popoverWidth: 260,
      options: _technicianOptions,
      onSelected: widget.onTechnicianChanged ?? (_) {},
    );
  }

  Widget _buildServiceFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Service',
      selectedLabel: widget.selectedService,
      selectedValue: widget.selectedService,
      isActive: widget.selectedService != null,
      popoverTitle: 'Service',
      icon: Icons.handyman_outlined,
      popoverWidth: 260,
      options: _serviceOptions,
      onSelected: widget.onServiceChanged ?? (_) {},
    );
  }

  Widget _buildDateRangeButton() {
    final today = DesktopDateRangePresets.todayDate();
    return DesktopDateRangeFilterButton(
      dateFrom: widget.query.dateFrom,
      dateTo: widget.query.dateTo,
      placeholder: 'Date Range',
      menuItems: DesktopDateRangePresets.appointmentsItems(today),
      onSelected: _applyDateSelection,
    );
  }
}
