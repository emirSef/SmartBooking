import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Result wrapper so `null` can mean a valid "All" selection.
class FilterPopoverSelection<T> {
  const FilterPopoverSelection(this.value);

  final T? value;
}

class FilterPopoverOption<T> {
  const FilterPopoverOption({
    required this.label,
    this.value,
    this.isAccent = false,
  });

  final T? value;
  final String label;
  final bool isAccent;
}

/// Shows a compact anchored popover below [anchorBox].
Future<FilterPopoverSelection<T>?> showDesktopFilterPopover<T>({
  required BuildContext context,
  required RenderBox anchorBox,
  required Widget Function(BuildContext dialogContext) builder,
  double width = 240,
}) async {
  final overlayBox =
      Overlay.of(context).context.findRenderObject()! as RenderBox;
  final offset = anchorBox.localToGlobal(Offset.zero, ancestor: overlayBox);
  final left = offset.dx.clamp(8.0, overlayBox.size.width - width - 8);

  return showGeneralDialog<FilterPopoverSelection<T>>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss filter menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(dialogContext).pop(),
              behavior: HitTestBehavior.translucent,
            ),
          ),
          Positioned(
            left: left,
            top: offset.dy + anchorBox.size.height + 6,
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: builder(dialogContext),
            ),
          ),
        ],
      );
    },
  );
}

class DesktopFilterPopoverButton<T> extends StatefulWidget {
  const DesktopFilterPopoverButton({
    super.key,
    required this.placeholder,
    required this.popoverTitle,
    required this.options,
    required this.onSelected,
    this.selectedLabel,
    this.selectedValue,
    this.isActive = false,
    this.icon,
    this.popoverWidth = 240,
    this.maxPopoverHeight = 320,
  });

  final String placeholder;
  final String? selectedLabel;
  final T? selectedValue;
  final bool isActive;
  final IconData? icon;
  final String popoverTitle;
  final List<FilterPopoverOption<T>> options;
  final ValueChanged<T?> onSelected;
  final double popoverWidth;
  final double maxPopoverHeight;

  @override
  State<DesktopFilterPopoverButton<T>> createState() =>
      _DesktopFilterPopoverButtonState<T>();
}

class _DesktopFilterPopoverButtonState<T>
    extends State<DesktopFilterPopoverButton<T>> {
  final GlobalKey _buttonKey = GlobalKey();

  Future<void> _openPopover() async {
    final buttonContext = _buttonKey.currentContext;
    if (buttonContext == null) {
      return;
    }

    final buttonBox = buttonContext.findRenderObject()! as RenderBox;
    final result = await showDesktopFilterPopover<T>(
      context: context,
      anchorBox: buttonBox,
      width: widget.popoverWidth,
      builder: (dialogContext) => DesktopFilterPopoverPanel(
        title: widget.popoverTitle,
        width: widget.popoverWidth,
        maxHeight: widget.maxPopoverHeight,
        children: widget.options.map((option) {
          final isSelected = _isSelected(option.value, widget.selectedValue);
          return DesktopFilterPopoverItem(
            label: option.label,
            isSelected: isSelected,
            isAccent: option.isAccent,
            onTap: () => Navigator.of(dialogContext).pop(
              FilterPopoverSelection<T>(option.value),
            ),
          );
        }).toList(),
      ),
    );

    if (result != null && mounted) {
      widget.onSelected(result.value);
    }
  }

  bool _isSelected(T? a, T? b) {
    return a == b;
  }

  String get _buttonLabel {
    if (widget.selectedLabel != null && widget.selectedLabel!.isNotEmpty) {
      return widget.selectedLabel!;
    }
    return widget.placeholder;
  }

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor:
          widget.isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
      side: BorderSide(
        color: widget.isActive ? AppTheme.primaryBlue : AppTheme.borderLight,
      ),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      minimumSize: const Size(0, 44),
    );

    final label = Text(
      _buttonLabel,
      overflow: TextOverflow.ellipsis,
    );

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        key: _buttonKey,
        onPressed: _openPopover,
        style: style,
        child: widget.icon == null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: label),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, size: 18),
                  const SizedBox(width: 8),
                  Flexible(child: label),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                ],
              ),
      ),
    );
  }
}

class DesktopFilterPopoverPanel extends StatelessWidget {
  const DesktopFilterPopoverPanel({
    super.key,
    required this.title,
    required this.children,
    this.width = 240,
    this.maxHeight = 320,
  });

  final String title;
  final List<Widget> children;
  final double width;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class DesktopFilterPopoverItem extends StatefulWidget {
  const DesktopFilterPopoverItem({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isAccent;

  @override
  State<DesktopFilterPopoverItem> createState() =>
      _DesktopFilterPopoverItemState();
}

class _DesktopFilterPopoverItemState extends State<DesktopFilterPopoverItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.isSelected
        ? AppTheme.primaryBlue.withValues(alpha: 0.10)
        : _hovered
            ? AppTheme.surface
            : Colors.transparent;

    final textColor = widget.isSelected || widget.isAccent
        ? AppTheme.primaryBlue
        : AppTheme.textPrimary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: backgroundColor,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: textColor,
                          fontWeight: widget.isSelected || widget.isAccent
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                  ),
                ),
                if (widget.isSelected)
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppTheme.primaryBlue,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
