import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_chip.dart';

/// Constrained, scrollable report table with horizontal overflow support.
class ReportScrollableTable extends StatelessWidget {
  const ReportScrollableTable({
    super.key,
    required this.columns,
    required this.rows,
    this.maxHeight = 380,
    this.minWidth = 960,
    this.footerText,
    this.actionsColumnIndex,
  });

  final List<DataColumn> columns;
  final List<DataRow> rows;
  final double maxHeight;
  final double minWidth;
  final String? footerText;

  /// When set, cells in this column are right-aligned (e.g. Actions column).
  final int? actionsColumnIndex;

  static const _rowHeight = 44.0;
  static const _headerHeight = 44.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final hasBoundedWidth = availableWidth.isFinite && availableWidth > 0;
        final tableWidth = hasBoundedWidth
            ? (availableWidth >= minWidth ? availableWidth : minWidth)
            : minWidth;
        final enableHorizontalScroll =
            hasBoundedWidth && tableWidth > availableWidth + 0.5;
        final columnSpacing = _resolveColumnSpacing(tableWidth, columns.length);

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

        Widget tableContent = SizedBox(
          width: tableWidth,
          child: Theme(
            data: Theme.of(context).copyWith(dataTableTheme: tableTheme),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppTheme.tableHeader),
              columnSpacing: columnSpacing,
              horizontalMargin: 20,
              columns: columns,
              rows: _alignActionRows(rows),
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Scrollbar(
                  thumbVisibility: rows.length > 6,
                  child: SingleChildScrollView(
                    primary: false,
                    child: tableContent,
                  ),
                ),
              ),
            ),
            if (footerText != null) ...[
              const SizedBox(height: 10),
              Text(
                footerText!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 12,
                    ),
              ),
            ],
          ],
        );
      },
    );
  }

  List<DataRow> _alignActionRows(List<DataRow> source) {
    final actionIndex = actionsColumnIndex;
    if (actionIndex == null) {
      return source;
    }

    return source.map((row) {
      if (actionIndex >= row.cells.length) {
        return row;
      }

      final cells = List<DataCell>.from(row.cells);
      final actionCell = cells[actionIndex];
      cells[actionIndex] = DataCell(
        Align(
          alignment: Alignment.centerRight,
          child: actionCell.child,
        ),
      );
      return DataRow(
        key: row.key,
        selected: row.selected,
        onSelectChanged: row.onSelectChanged,
        color: row.color,
        cells: cells,
      );
    }).toList();
  }

  double _resolveColumnSpacing(double tableWidth, int columnCount) {
    if (columnCount <= 1) {
      return 32;
    }
    final spread = (tableWidth - 280) / columnCount;
    return spread.clamp(24, 88);
  }
}

/// White card wrapper for report tables with title and summary.
class ReportTableCard extends StatelessWidget {
  const ReportTableCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SectionHeader(title: title, subtitle: subtitle),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class ReportTableCells {
  ReportTableCells._();

  static DataCell text(
    String value, {
    FontWeight? fontWeight,
    TextAlign align = TextAlign.start,
  }) {
    return DataCell(
      Align(
        alignment: _alignmentFor(align),
        child: Text(
          value,
          textAlign: align,
          style: TextStyle(fontWeight: fontWeight),
        ),
      ),
    );
  }

  static DataCell number(String value) {
    return text(value, align: TextAlign.end, fontWeight: FontWeight.w600);
  }

  static DataCell chip(StatusChip chip) {
    return DataCell(chip);
  }

  static Alignment _alignmentFor(TextAlign align) {
    switch (align) {
      case TextAlign.end:
      case TextAlign.right:
        return Alignment.centerRight;
      case TextAlign.center:
        return Alignment.center;
      default:
        return Alignment.centerLeft;
    }
  }
}
