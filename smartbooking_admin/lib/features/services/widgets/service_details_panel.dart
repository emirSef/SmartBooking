import 'package:flutter/material.dart';

import '../../../core/formatters/currency_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/status_views.dart';
import '../models/service_models.dart';

class ServiceDetailsPanel extends StatelessWidget {
  const ServiceDetailsPanel({
    super.key,
    required this.service,
    required this.isLoading,
    required this.isActionInProgress,
    required this.onClose,
    required this.onEdit,
    required this.onDelete,
  });

  final ServiceItem? service;
  final bool isLoading;
  final bool isActionInProgress;
  final VoidCallback onClose;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withValues(alpha: 0.08),
                  AppTheme.accentPurple.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: const Border(
                bottom: BorderSide(color: AppTheme.borderLight),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Service Details',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Close details',
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const LoadingView(message: 'Loading details...')
                : service == null
                    ? Center(
                        child: Text(
                          'Select a service to view details.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textMuted,
                              ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _DetailsThumbnail(imageUrl: service!.imageUrl),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service!.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      StatusChip(
                                        label: service!.serviceCategoryName,
                                        variant: StatusChipVariant.purple,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'DESCRIPTION',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              service!.description.trim().isEmpty
                                  ? 'No description provided.'
                                  : service!.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Price',
                                    value: CurrencyFormatter.format(service!.price),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Duration',
                                    value: '${service!.durationMinutes} min',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    label: 'Avg. rating',
                                    value: service!.averageRating == null
                                        ? 'N/A'
                                        : '${service!.averageRating!.toStringAsFixed(1)} ★',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Reviews',
                                    value: '${service!.reviewCount}',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            StatusChip(
                              label: service!.isActive ? 'Active' : 'Inactive',
                              variant: service!.isActive
                                  ? StatusChipVariant.success
                                  : StatusChipVariant.danger,
                            ),
                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: isActionInProgress ? null : onEdit,
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Edit service'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(44),
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: isActionInProgress ? null : onDelete,
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: const Text('Delete / deactivate'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.danger,
                                side: const BorderSide(color: AppTheme.danger),
                                minimumSize: const Size.fromHeight(44),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DetailsThumbnail extends StatelessWidget {
  const _DetailsThumbnail({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final placeholder = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.handyman_outlined,
        color: Colors.white,
      ),
    );

    if (url.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        url,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontSize: 16,
                ),
          ),
        ],
      ),
    );
  }
}
