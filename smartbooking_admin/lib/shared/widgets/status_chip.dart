import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum StatusChipVariant {
  success,
  warning,
  info,
  danger,
  purple,
  neutral,
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.variant = StatusChipVariant.neutral,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final StatusChipVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.foreground.withValues(alpha: 0.12),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        style: TextStyle(
          color: colors.foreground,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  _ChipColors _resolveColors() {
    if (backgroundColor != null && foregroundColor != null) {
      return _ChipColors(
        background: backgroundColor!,
        foreground: foregroundColor!,
      );
    }

    switch (variant) {
      case StatusChipVariant.success:
        return const _ChipColors(
          background: AppTheme.successBg,
          foreground: AppTheme.success,
        );
      case StatusChipVariant.warning:
        return const _ChipColors(
          background: AppTheme.warningBg,
          foreground: AppTheme.warning,
        );
      case StatusChipVariant.info:
        return const _ChipColors(
          background: AppTheme.infoBg,
          foreground: AppTheme.primaryBlue,
        );
      case StatusChipVariant.danger:
        return const _ChipColors(
          background: AppTheme.dangerBg,
          foreground: AppTheme.danger,
        );
      case StatusChipVariant.purple:
        return const _ChipColors(
          background: Color(0xFFEDE9FE),
          foreground: AppTheme.accentPurple,
        );
      case StatusChipVariant.neutral:
        return const _ChipColors(
          background: Color(0xFFF1F5F9),
          foreground: AppTheme.textSecondary,
        );
    }
  }
}

class _ChipColors {
  const _ChipColors({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}
