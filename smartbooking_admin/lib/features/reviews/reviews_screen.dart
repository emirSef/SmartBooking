import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_list_table.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/desktop_filter_popover.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/status_views.dart';
import 'models/review_models.dart';
import 'providers/reviews_provider.dart';
import 'widgets/reject_review_dialog.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  String? _statusFilter;
  int? _ratingFilter;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(reviewsProvider.notifier).load(resetPage: true));
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF047857),
      ),
    );
  }

  ReviewsQuery _buildQuery() {
    bool? isApproved;
    if (_statusFilter == 'approved') {
      isApproved = true;
    } else if (_statusFilter == 'pending') {
      isApproved = false;
    }

    return ReviewsQuery(
      isApproved: isApproved,
      rating: _ratingFilter,
      page: 1,
    );
  }

  void _applyFilters() {
    ref.read(reviewsProvider.notifier).applyFilters(_buildQuery());
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = null;
      _ratingFilter = null;
    });
    _applyFilters();
  }

  StatusChipVariant _statusVariant(AdminReviewItem review) {
    if (review.isApproved) {
      return StatusChipVariant.success;
    }
    if (review.moderationStatus.toLowerCase() == 'rejected') {
      return StatusChipVariant.danger;
    }
    return StatusChipVariant.warning;
  }

  String _statusLabel(AdminReviewItem review) {
    if (review.isApproved) {
      return 'Approved';
    }
    return review.moderationStatus;
  }

  Future<void> _approve(AdminReviewItem review) async {
    try {
      await ref.read(reviewsProvider.notifier).approve(review.id);
    } catch (_) {}
  }

  Future<void> _reject(AdminReviewItem review) async {
    final reason = await showRejectReviewDialog(
      context: context,
      userName: review.userName,
      serviceName: review.serviceName,
    );
    if (reason == null) {
      return;
    }
    try {
      await ref.read(reviewsProvider.notifier).reject(review.id, reason: reason);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ReviewsState>(reviewsProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        _showSnackBar(next.successMessage!, isError: false);
        ref.read(reviewsProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        _showSnackBar(next.errorMessage!, isError: true);
        ref.read(reviewsProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(reviewsProvider);
    final notifier = ref.read(reviewsProvider.notifier);
    final page = state.page;
    final hasFilters = _statusFilter != null || _ratingFilter != null;

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Review Moderation',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 32,
                  letterSpacing: -0.8,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Moderate customer reviews before they appear publicly.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 15,
                ),
          ),
          const SizedBox(height: 20),
          _ReviewsFilterBar(
            statusFilter: _statusFilter,
            ratingFilter: _ratingFilter,
            enabled: !state.isActionInProgress,
            hasFilters: hasFilters,
            onStatusChanged: (value) {
              setState(() => _statusFilter = value);
              _applyFilters();
            },
            onRatingChanged: (value) {
              setState(() => _ratingFilter = value);
              _applyFilters();
            },
            onClear: _clearFilters,
          ),
          const SizedBox(height: 16),
          if (state.isLoading && page == null)
            const Expanded(child: LoadingView(message: 'Loading reviews...'))
          else if (state.errorMessage != null && page == null)
            Expanded(
              child: ErrorView(
                message: state.errorMessage!,
                onRetry: () => notifier.load(resetPage: true),
              ),
            )
          else if (page == null || page.items.isEmpty)
            const Expanded(
              child: EmptyStateView(
                title: 'No reviews found',
                message: 'No reviews match the selected filters.',
                icon: Icons.rate_review_outlined,
              ),
            )
          else
            Expanded(
              child: AdminDataCard(
                isLoading: state.isLoading,
                footer: AdminPaginationBar(
                  page: page.page,
                  pageSize: page.pageSize,
                  totalPages: page.totalPages,
                  totalCount: page.totalCount,
                  label: 'reviews',
                  onPrevious: page.page > 1
                      ? () => notifier.goToPage(page.page - 1)
                      : null,
                  onNext: page.page < page.totalPages
                      ? () => notifier.goToPage(page.page + 1)
                      : null,
                ),
                rows: page.items
                    .map(
                      (review) => _ReviewCard(
                        review: review,
                        statusLabel: _statusLabel(review),
                        statusVariant: _statusVariant(review),
                        actionsEnabled: !state.isActionInProgress,
                        onApprove: () => _approve(review),
                        onReject: () => _reject(review),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReviewsFilterBar extends StatelessWidget {
  const _ReviewsFilterBar({
    required this.statusFilter,
    required this.ratingFilter,
    required this.enabled,
    required this.hasFilters,
    required this.onStatusChanged,
    required this.onRatingChanged,
    required this.onClear,
  });

  final String? statusFilter;
  final int? ratingFilter;
  final bool enabled;
  final bool hasFilters;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<int?> onRatingChanged;
  final VoidCallback onClear;

  String? get _statusLabel {
    switch (statusFilter) {
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending';
      default:
        return null;
    }
  }

  String? get _ratingLabel {
    if (ratingFilter == null) {
      return null;
    }
    return ratingFilter == 1 ? '1 star' : '$ratingFilter stars';
  }

  List<FilterPopoverOption<String?>> get _statusOptions => const [
        FilterPopoverOption<String?>(label: 'All statuses', value: null),
        FilterPopoverOption<String?>(label: 'Pending', value: 'pending'),
        FilterPopoverOption<String?>(label: 'Approved', value: 'approved'),
      ];

  List<FilterPopoverOption<int?>> get _ratingOptions => const [
        FilterPopoverOption<int?>(label: 'All ratings', value: null),
        FilterPopoverOption<int?>(label: '5 stars', value: 5),
        FilterPopoverOption<int?>(label: '4 stars', value: 4),
        FilterPopoverOption<int?>(label: '3 stars', value: 3),
        FilterPopoverOption<int?>(label: '2 stars', value: 2),
        FilterPopoverOption<int?>(label: '1 star', value: 1),
      ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final status = SizedBox(width: 160, child: _buildStatusFilter());
          final rating = SizedBox(width: 170, child: _buildRatingFilter());
          final reset = TextButton(
            onPressed: hasFilters && enabled ? onClear : null,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            child: const Text('Reset Filters'),
          );

          if (constraints.maxWidth >= 720) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                status,
                const SizedBox(width: 12),
                rating,
                const Spacer(),
                reset,
              ],
            );
          }

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [status, rating, reset],
          );
        },
      ),
    );
  }

  Widget _buildStatusFilter() {
    return DesktopFilterPopoverButton<String?>(
      placeholder: 'Status',
      selectedLabel: _statusLabel,
      selectedValue: statusFilter,
      isActive: statusFilter != null,
      popoverTitle: 'Status',
      icon: Icons.flag_outlined,
      options: _statusOptions,
      onSelected: enabled ? onStatusChanged : (_) {},
    );
  }

  Widget _buildRatingFilter() {
    return DesktopFilterPopoverButton<int?>(
      placeholder: 'Rating',
      selectedLabel: _ratingLabel,
      selectedValue: ratingFilter,
      isActive: ratingFilter != null,
      popoverTitle: 'Rating',
      icon: Icons.star_outline_rounded,
      options: _ratingOptions,
      onSelected: enabled ? onRatingChanged : (_) {},
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.statusLabel,
    required this.statusVariant,
    required this.actionsEnabled,
    required this.onApprove,
    required this.onReject,
  });

  final AdminReviewItem review;
  final String statusLabel;
  final StatusChipVariant statusVariant;
  final bool actionsEnabled;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  static final _dateFormat = DateFormat('dd MMM yyyy, HH:mm');

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasComment = review.comment != null && review.comment!.trim().isNotEmpty;
    final hasRejection =
        review.rejectionReason != null && review.rejectionReason!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppTheme.brandGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _initials(review.userName),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      review.userName,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(label: statusLabel, variant: statusVariant),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _ServiceChip(label: review.serviceName),
                  const SizedBox(width: 10),
                  _RatingStars(rating: review.rating),
                  const SizedBox(width: 6),
                  Text(
                    '${review.rating}.0',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              if (hasComment) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Text(
                    review.comment!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                  ),
                ),
              ],
              if (hasRejection) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.block_rounded,
                        size: 15, color: AppTheme.danger),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Rejection reason: ${review.rejectionReason}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.danger,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 14, color: AppTheme.textHint),
                  const SizedBox(width: 6),
                  Text(
                    _dateFormat.format(review.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textHint,
                        ),
                  ),
                  const Spacer(),
                  if (review.isPending) ...[
                    FilledButton.icon(
                      onPressed: actionsEnabled ? onApprove : null,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Approve'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: actionsEnabled ? onReject : null,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: const BorderSide(color: AppTheme.danger),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.infoBg.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryBlue,
        ),
      ),
    );
  }
}

class _RatingStars extends StatelessWidget {
  const _RatingStars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 18,
          color: index < rating ? const Color(0xFFF59E0B) : AppTheme.textHint,
        );
      }),
    );
  }
}
