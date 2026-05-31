import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AppSpacing {
  AppSpacing._();

  static const double page = 20;
  static const double section = 16;
  static const double card = 16;
  static const double item = 12;
  static const double chipGap = 8;
}

class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.45),
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Icon(Icons.build_rounded, color: Colors.white, size: size),
    );
  }
}

class AppSectionTitle extends StatelessWidget {
  const AppSectionTitle({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class AppPageTitle extends StatelessWidget {
  const AppPageTitle({
    super.key,
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.35,
                ),
          ),
        ],
      ],
    );
  }
}

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppTheme.textMuted.withValues(alpha: 0.85)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppTheme.danger.withValues(alpha: 0.85)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 16),
            AppPrimaryButton(
              label: 'Retry',
              onPressed: onRetry,
              expanded: false,
            ),
          ],
        ),
      ),
    );
  }
}

class AppMessageCard extends StatelessWidget {
  const AppMessageCard({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: AppTheme.textMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor ?? AppTheme.primaryBlue,
        minimumSize: Size(expanded ? double.infinity : 0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

enum AppStatusChipVariant {
  info,
  success,
  warning,
  danger,
  purple,
  neutral,
}

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({
    super.key,
    required this.label,
    this.variant = AppStatusChipVariant.info,
    this.icon,
  });

  final String label;
  final AppStatusChipVariant variant;
  final IconData? icon;

  factory AppStatusChip.appointment(int statusId, String label) {
    return AppStatusChip(
      label: label,
      variant: _appointmentVariant(statusId),
    );
  }

  factory AppStatusChip.payment(int statusId, String label) {
    return AppStatusChip(
      label: label,
      variant: _paymentVariant(statusId),
    );
  }

  static AppStatusChipVariant _appointmentVariant(int statusId) {
    switch (statusId) {
      case 1:
        return AppStatusChipVariant.info;
      case 2:
        return AppStatusChipVariant.purple;
      case 3:
        return AppStatusChipVariant.warning;
      case 4:
        return AppStatusChipVariant.success;
      case 5:
        return AppStatusChipVariant.danger;
      default:
        return AppStatusChipVariant.neutral;
    }
  }

  static AppStatusChipVariant _paymentVariant(int statusId) {
    switch (statusId) {
      case 1:
        return AppStatusChipVariant.info;
      case 2:
        return AppStatusChipVariant.success;
      case 3:
        return AppStatusChipVariant.danger;
      case 4:
        return AppStatusChipVariant.purple;
      default:
        return AppStatusChipVariant.neutral;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors(variant);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colors(AppStatusChipVariant variant) {
    switch (variant) {
      case AppStatusChipVariant.info:
        return (AppTheme.primaryBlue.withValues(alpha: 0.12), AppTheme.primaryBlue);
      case AppStatusChipVariant.purple:
        return (AppTheme.accentPurple.withValues(alpha: 0.12), AppTheme.accentPurple);
      case AppStatusChipVariant.warning:
        return (const Color(0xFFFEF3C7), const Color(0xFFB45309));
      case AppStatusChipVariant.success:
        return (const Color(0xFFD1FAE5), AppTheme.success);
      case AppStatusChipVariant.danger:
        return (AppTheme.dangerBg, AppTheme.danger);
      case AppStatusChipVariant.neutral:
        return (AppTheme.borderLight, AppTheme.textSecondary);
    }
  }
}

class AppInfoCard extends StatelessWidget {
  const AppInfoCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline_rounded,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryBlue.withValues(alpha: 0.9)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AppFilterChipRow extends StatelessWidget {
  const AppFilterChipRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : AppSpacing.chipGap),
              child: FilterChip(
                label: Text(
                  labels[i],
                  overflow: TextOverflow.ellipsis,
                ),
                selected: selectedIndex == i,
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onSelected: (_) => onSelected(i),
                selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.12),
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: selectedIndex == i ? AppTheme.primaryBlue : AppTheme.borderLight,
                ),
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: selectedIndex == i ? AppTheme.primaryBlue : AppTheme.textSecondary,
                  fontWeight: selectedIndex == i ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppTabScreen extends StatelessWidget {
  const AppTabScreen({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.header,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageTitle(title: title, subtitle: subtitle),
              if (header != null) ...[
                const SizedBox(height: AppSpacing.section),
                header!,
              ],
              const SizedBox(height: AppSpacing.section),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
