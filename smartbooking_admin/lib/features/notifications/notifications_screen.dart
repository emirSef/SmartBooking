import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_list_table.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/status_views.dart';
import 'models/notification_models.dart';
import 'providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool? _readFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final notifier = ref.read(notificationsProvider.notifier);
      notifier.load(resetPage: true);
      notifier.startPolling();
    });
  }

  @override
  void dispose() {
    ref.read(notificationsProvider.notifier).stopPolling();
    super.dispose();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF047857),
      ),
    );
  }

  void _applyFilters() {
    ref.read(notificationsProvider.notifier).applyFilters(
          NotificationsQuery(isRead: _readFilter, page: 1),
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<NotificationsState>(notificationsProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        _showSnackBar(next.successMessage!, isError: false);
        ref.read(notificationsProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        _showSnackBar(next.errorMessage!, isError: true);
        ref.read(notificationsProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final page = state.page;
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');
    final hasUnread = state.unreadCount > 0;

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 32,
                            letterSpacing: -0.8,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'System alerts for your admin account. Refreshes every 45 seconds.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textMuted,
                            fontSize: 15,
                          ),
                    ),
                  ],
                ),
              ),
              if (hasUnread)
                FilledButton.icon(
                  onPressed: state.isActionInProgress
                      ? null
                      : () => notifier.markAllAsRead(),
                  icon: const Icon(Icons.done_all, size: 18),
                  label: const Text('Mark all read'),
                ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: state.isLoading ? null : () => notifier.refresh(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (state.isLoading && page == null)
            const Expanded(child: LoadingView(message: 'Loading notifications...'))
          else if (state.errorMessage != null && page == null)
            Expanded(
              child: ErrorView(
                message: state.errorMessage!,
                onRetry: () => notifier.load(resetPage: true),
              ),
            )
          else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 160,
                        child: DropdownButtonFormField<bool?>(
                          initialValue: _readFilter,
                          decoration: const InputDecoration(labelText: 'Filter'),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('All')),
                            DropdownMenuItem(value: false, child: Text('Unread')),
                            DropdownMenuItem(value: true, child: Text('Read')),
                          ],
                          onChanged: state.isActionInProgress
                              ? null
                              : (value) {
                                  setState(() => _readFilter = value);
                                  _applyFilters();
                                },
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (hasUnread)
                        StatusChip(
                          label: '${state.unreadCount} unread',
                          variant: StatusChipVariant.info,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: page == null || page.items.isEmpty
                        ? const EmptyStateView(
                            title: 'No notifications',
                            message: 'You are all caught up.',
                            icon: Icons.notifications_none_outlined,
                          )
                        : AdminDataCard(
                            isLoading: state.isLoading,
                            footer: AdminPaginationBar(
                              page: page.page,
                              pageSize: page.pageSize,
                              totalPages: page.totalPages,
                              totalCount: page.totalCount,
                              label: 'notifications',
                              onPrevious: page.page > 1
                                  ? () => notifier.goToPage(page.page - 1)
                                  : null,
                              onNext: page.page < page.totalPages
                                  ? () => notifier.goToPage(page.page + 1)
                                  : null,
                            ),
                            rows: page.items.map((notification) {
                              return _NotificationRow(
                                notification: notification,
                                dateFormat: dateFormat,
                                isActionInProgress: state.isActionInProgress,
                                onMarkRead: notification.isRead
                                    ? null
                                    : () => notifier.markAsRead(notification.id),
                              );
                            }).toList(),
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

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.notification,
    required this.dateFormat,
    required this.isActionInProgress,
    this.onMarkRead,
  });

  final AdminNotification notification;
  final DateFormat dateFormat;
  final bool isActionInProgress;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: notification.isRead
          ? Colors.transparent
          : AppTheme.primaryBlue.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: notification.isRead
                    ? AppTheme.borderLight
                    : AppTheme.primaryBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconForType(notification.notificationType),
                size: 20,
                color: notification.isRead ? AppTheme.textMuted : AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight:
                                    notification.isRead ? FontWeight.w500 : FontWeight.w700,
                              ),
                        ),
                      ),
                      StatusChip(
                        label: notification.isRead ? 'Read' : 'Unread',
                        variant: notification.isRead
                            ? StatusChipVariant.neutral
                            : StatusChipVariant.info,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${notification.notificationType} · ${dateFormat.format(notification.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textHint,
                        ),
                  ),
                ],
              ),
            ),
            if (onMarkRead != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: isActionInProgress ? null : onMarkRead,
                child: const Text('Mark read'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'appointment':
        return Icons.event_note_outlined;
      case 'payment':
        return Icons.payments_outlined;
      case 'review':
        return Icons.rate_review_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }
}
