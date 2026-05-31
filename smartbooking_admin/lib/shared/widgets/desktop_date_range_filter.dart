import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import 'desktop_filter_popover.dart';

class DateRangeFilterSelection {
  const DateRangeFilterSelection({
    this.dateFrom,
    this.dateTo,
    this.clear = false,
    this.requestCustom = false,
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final bool clear;
  final bool requestCustom;
}

class DesktopDateRangeMenuItem {
  const DesktopDateRangeMenuItem({
    required this.label,
    this.selection,
    this.requestCustom = false,
    this.isClear = false,
  });

  final String label;
  final DateRangeFilterSelection? selection;
  final bool requestCustom;
  final bool isClear;
}

class DesktopDateRangePresets {
  DesktopDateRangePresets._();

  static DateTime todayDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static DateRangeFilterSelection singleDay(DateTime referenceDate) {
    return DateRangeFilterSelection(dateFrom: referenceDate, dateTo: referenceDate);
  }

  static DateRangeFilterSelection last7Days(DateTime referenceDate) {
    return DateRangeFilterSelection(
      dateFrom: referenceDate.subtract(const Duration(days: 6)),
      dateTo: referenceDate,
    );
  }

  static DateRangeFilterSelection last30Days(DateTime referenceDate) {
    return DateRangeFilterSelection(
      dateFrom: referenceDate.subtract(const Duration(days: 29)),
      dateTo: referenceDate,
    );
  }

  static DateRangeFilterSelection thisMonth(DateTime referenceDate) {
    return DateRangeFilterSelection(
      dateFrom: DateTime(referenceDate.year, referenceDate.month),
      dateTo: referenceDate,
    );
  }

  static List<DesktopDateRangeMenuItem> appointmentsItems(DateTime referenceDate) {
    return [
      DesktopDateRangeMenuItem(
        label: 'Today',
        selection: singleDay(referenceDate),
      ),
      DesktopDateRangeMenuItem(
        label: 'Last 7 Days',
        selection: last7Days(referenceDate),
      ),
      DesktopDateRangeMenuItem(
        label: 'This Month',
        selection: thisMonth(referenceDate),
      ),
      const DesktopDateRangeMenuItem(
        label: 'Custom Range...',
        requestCustom: true,
      ),
      const DesktopDateRangeMenuItem(
        label: 'Clear date range',
        isClear: true,
        selection: DateRangeFilterSelection(clear: true),
      ),
    ];
  }

  static List<DesktopDateRangeMenuItem> reportsItems(DateTime referenceDate) {
    return [
      DesktopDateRangeMenuItem(
        label: 'Last 30 Days',
        selection: last30Days(referenceDate),
      ),
      DesktopDateRangeMenuItem(
        label: 'Last 7 Days',
        selection: last7Days(referenceDate),
      ),
      DesktopDateRangeMenuItem(
        label: 'This Month',
        selection: thisMonth(referenceDate),
      ),
      const DesktopDateRangeMenuItem(
        label: 'Custom Range...',
        requestCustom: true,
      ),
      const DesktopDateRangeMenuItem(
        label: 'Clear date range',
        isClear: true,
        selection: DateRangeFilterSelection(clear: true),
      ),
    ];
  }
}

class DesktopDateRangeFilterButton extends StatefulWidget {
  const DesktopDateRangeFilterButton({
    super.key,
    required this.dateFrom,
    required this.dateTo,
    required this.onSelected,
    required this.menuItems,
    this.placeholder = 'Date Range',
    this.emptySelectionLabel,
    this.popoverWidth = 240,
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String placeholder;
  final String? emptySelectionLabel;
  final List<DesktopDateRangeMenuItem> menuItems;
  final ValueChanged<DateRangeFilterSelection> onSelected;
  final double popoverWidth;

  @override
  State<DesktopDateRangeFilterButton> createState() =>
      _DesktopDateRangeFilterButtonState();
}

class _DesktopDateRangeFilterButtonState extends State<DesktopDateRangeFilterButton> {
  final GlobalKey _buttonKey = GlobalKey();

  bool get _hasDateFilter => widget.dateFrom != null || widget.dateTo != null;

  String _dateRangeLabel() {
    if (!_hasDateFilter) {
      return widget.emptySelectionLabel ?? widget.placeholder;
    }

    final format = DateFormat('MMM d, yyyy');
    if (widget.dateFrom != null && widget.dateTo != null) {
      return '${format.format(widget.dateFrom!)} – ${format.format(widget.dateTo!)}';
    }
    if (widget.dateFrom != null) {
      return 'From ${format.format(widget.dateFrom!)}';
    }
    return 'Until ${format.format(widget.dateTo!)}';
  }

  Future<void> _showDateRangeMenu() async {
    final buttonContext = _buttonKey.currentContext;
    if (buttonContext == null) {
      return;
    }

    final buttonBox = buttonContext.findRenderObject()! as RenderBox;

    final result = await showDesktopFilterPopover<DateRangeFilterSelection>(
      context: context,
      anchorBox: buttonBox,
      width: widget.popoverWidth,
      builder: (dialogContext) => DesktopDateRangePopoverPanel(
        menuItems: widget.menuItems,
        onSelect: (selection) => Navigator.of(dialogContext).pop(
          FilterPopoverSelection(selection),
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    final selection = result.value;
    if (selection == null) {
      return;
    }

    if (selection.requestCustom) {
      final custom = await _showCustomRangeDialog();
      if (custom != null && mounted) {
        widget.onSelected(custom);
      }
      return;
    }

    widget.onSelected(selection);
  }

  Future<DateRangeFilterSelection?> _showCustomRangeDialog() async {
    DateTime? from = widget.dateFrom;
    DateTime? to = widget.dateTo;
    final dateFormat = DateFormat('MMM d, yyyy');

    return showDialog<DateRangeFilterSelection>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate({required bool isFrom}) async {
              final initial = isFrom ? from : to;
              final picked = await showDatePicker(
                context: context,
                initialDate: initial ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                helpText: isFrom ? 'Select start date' : 'Select end date',
              );

              if (picked == null) {
                return;
              }

              setDialogState(() {
                if (isFrom) {
                  from = DateTime(picked.year, picked.month, picked.day);
                  if (to != null && to!.isBefore(from!)) {
                    to = from;
                  }
                } else {
                  to = DateTime(picked.year, picked.month, picked.day);
                }
              });
            }

            final canApply = from != null && to != null;

            return AlertDialog(
              title: const Text('Custom Range'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => pickDate(isFrom: true),
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          from == null ? 'Date from' : dateFormat.format(from!),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => pickDate(isFrom: false),
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          to == null ? 'Date to' : dateFormat.format(to!),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: canApply
                      ? () => Navigator.of(dialogContext).pop(
                            DateRangeFilterSelection(dateFrom: from, dateTo: to),
                          )
                      : null,
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: _buttonKey,
      onPressed: _showDateRangeMenu,
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              _dateRangeLabel(),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            _hasDateFilter ? AppTheme.primaryBlue : AppTheme.textSecondary,
        side: BorderSide(
          color: _hasDateFilter ? AppTheme.primaryBlue : AppTheme.borderLight,
        ),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        minimumSize: const Size(0, 44),
      ),
    );
  }
}

class DesktopDateRangePopoverPanel extends StatelessWidget {
  const DesktopDateRangePopoverPanel({
    super.key,
    required this.menuItems,
    required this.onSelect,
  });

  final List<DesktopDateRangeMenuItem> menuItems;
  final ValueChanged<DateRangeFilterSelection> onSelect;

  @override
  Widget build(BuildContext context) {
    return DesktopFilterPopoverPanel(
      title: 'Date Range',
      children: [
        for (var i = 0; i < menuItems.length; i++) ...[
          if (menuItems[i].isClear && i > 0) const Divider(height: 1),
          DesktopFilterPopoverItem(
            label: menuItems[i].label,
            isAccent: menuItems[i].isClear,
            onTap: () {
              if (menuItems[i].requestCustom) {
                onSelect(const DateRangeFilterSelection(requestCustom: true));
                return;
              }
              onSelect(
                menuItems[i].selection ??
                    const DateRangeFilterSelection(clear: true),
              );
            },
          ),
        ],
      ],
    );
  }
}
