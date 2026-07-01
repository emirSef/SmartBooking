import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/formatters/display_formatters.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import 'providers/services_provider.dart';

class ServiceDetailsScreen extends ConsumerStatefulWidget {
  const ServiceDetailsScreen({
    super.key,
    required this.serviceId,
  });

  final String serviceId;

  @override
  ConsumerState<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends ConsumerState<ServiceDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(serviceDetailsProvider(widget.serviceId).notifier).loadService(),
    );
  }

  Future<void> _refresh() {
    return ref.read(serviceDetailsProvider(widget.serviceId).notifier).loadService();
  }

  void _bookAppointment() {
    context.push('/booking/${widget.serviceId}');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceDetailsProvider(widget.serviceId));
    final service = state.service;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          service?.name ?? 'Service Details',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _buildBody(state),
      bottomNavigationBar: service == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 16),
                child: AppPrimaryButton(
                  label: 'Book Appointment',
                  onPressed: _bookAppointment,
                  backgroundColor: AppTheme.accentPurple,
                ),
              ),
            ),
    );
  }

  Widget _buildBody(ServiceDetailsState state) {
    if (state.isLoading && state.service == null) {
      return const AppLoadingState();
    }

    if (state.errorMessage != null && state.service == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: AppMessageCard(
            icon: Icons.error_outline,
            message: state.errorMessage!,
            actionLabel: 'Retry',
            onAction: _refresh,
          ),
        ),
      );
    }

    final service = state.service;
    if (service == null) {
      return const SizedBox.shrink();
    }

    final durationLabel = DurationFormatter.formatMinutes(service.durationMinutes);
    final ratingLabel = RatingFormatter.format(
      service.averageRating,
      reviewCount: service.reviewCount,
    );

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppTheme.primaryBlue,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (service.imageUrl != null && service.imageUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                child: Image.network(
                  service.imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.home_repair_service_outlined,
                          color: AppTheme.primaryBlue,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            if (service.categoryName.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                service.categoryName,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    CurrencyFormatter.formatFixed(service.price),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentPurple,
                        ),
                  ),
                  if (durationLabel.isNotEmpty || ratingLabel != null) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (durationLabel.isNotEmpty)
                          _DetailChip(
                            icon: Icons.schedule_outlined,
                            label: durationLabel,
                          ),
                        if (ratingLabel != null)
                          _DetailChip(
                            icon: Icons.star_rounded,
                            label: ratingLabel,
                            iconColor: const Color(0xFFF59E0B),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    service.description.trim().isEmpty
                        ? service.shortDescription
                        : service.description.trim(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor ?? AppTheme.textMuted),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
