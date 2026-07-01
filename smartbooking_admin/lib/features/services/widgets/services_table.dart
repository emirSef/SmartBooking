import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/service_models.dart';

class ServicesTable extends StatelessWidget {
  const ServicesTable({
    super.key,
    required this.items,
    required this.selectedId,
    required this.isActionInProgress,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    this.footer,
  });

  final List<ServiceItem> items;
  final String? selectedId;
  final bool isActionInProgress;
  final ValueChanged<ServiceItem> onView;
  final ValueChanged<ServiceItem> onEdit;
  final ValueChanged<ServiceItem> onDelete;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableMinWidth = constraints.maxWidth > 720
            ? constraints.maxWidth
            : 980.0;

        return AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: SectionHeader(
                  title: 'Services',
                  subtitle: 'Manage available service offerings and pricing',
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    primary: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: tableMinWidth),
                      child: DataTable(
                        showCheckboxColumn: false,
                        headingRowColor:
                            WidgetStateProperty.all(AppTheme.tableHeader),
                        columnSpacing: 24,
                        horizontalMargin: 20,
                        columns: const [
                          DataColumn(label: Text('Service name')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Duration')),
                          DataColumn(label: Text('Price')),
                          DataColumn(label: Text('Rating')),
                          DataColumn(label: Text('Status')),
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
                                return AppTheme.primaryBlue
                                    .withValues(alpha: 0.06);
                              }
                              return null;
                            }),
                            cells: [
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _ServiceThumbnail(imageUrl: item.imageUrl),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          item.serviceCategoryName,
                                          style: const TextStyle(
                                            color: AppTheme.textMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              DataCell(Text(item.serviceCategoryName)),
                              DataCell(Text('${item.durationMinutes} min')),
                              DataCell(
                                Text(
                                  CurrencyFormatter.format(item.price),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  item.averageRating == null
                                      ? 'N/A'
                                      : '${item.averageRating!.toStringAsFixed(1)} ★ (${item.reviewCount})',
                                ),
                              ),
                              DataCell(
                                StatusChip(
                                  label: item.isActive ? 'Active' : 'Inactive',
                                  variant: item.isActive
                                      ? StatusChipVariant.success
                                      : StatusChipVariant.danger,
                                ),
                              ),
                              DataCell(
                                _ServiceRowActions(
                                  item: item,
                                  isActionInProgress: isActionInProgress,
                                  onView: onView,
                                  onEdit: onEdit,
                                  onDelete: onDelete,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              if (footer != null) ...[
                const Divider(height: 1),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: footer!,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ServiceThumbnail extends StatelessWidget {
  const _ServiceThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final placeholder = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.handyman_outlined,
        size: 18,
        color: AppTheme.primaryBlue,
      ),
    );

    if (url.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

class _ServiceRowActions extends StatelessWidget {
  const _ServiceRowActions({
    required this.item,
    required this.isActionInProgress,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final ServiceItem item;
  final bool isActionInProgress;
  final ValueChanged<ServiceItem> onView;
  final ValueChanged<ServiceItem> onEdit;
  final ValueChanged<ServiceItem> onDelete;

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
        _TableActionButton(
          tooltip: 'Edit service',
          icon: Icons.edit_outlined,
          color: AppTheme.primaryBlue,
          onPressed: isActionInProgress ? null : () => onEdit(item),
        ),
        _TableActionButton(
          tooltip: 'Delete / deactivate',
          icon: Icons.delete_outline,
          color: AppTheme.danger,
          onPressed: isActionInProgress ? null : () => onDelete(item),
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
        icon: Icon(icon, size: 20),
        color: color,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
