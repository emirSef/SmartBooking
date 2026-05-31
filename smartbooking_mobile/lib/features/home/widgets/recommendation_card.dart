import 'package:flutter/material.dart';

import '../../../core/formatters/display_formatters.dart';
import '../../../core/theme/app_theme.dart';
import '../../services/models/service_models.dart';

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    super.key,
    required this.service,
    required this.onBookNow,
    this.onTap,
  });

  final ServiceItem service;
  final VoidCallback onBookNow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final durationLabel = DurationFormatter.formatMinutes(service.durationMinutes);
    final ratingLabel = RatingFormatter.format(
      service.averageRating,
      reviewCount: service.reviewCount,
    );
    final reason = service.reason ?? 'Recommended for you';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        service.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      CurrencyFormatter.format(service.price),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentPurple,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  reason,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                        height: 1.35,
                      ),
                ),
                if (durationLabel.isNotEmpty || ratingLabel != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (durationLabel.isNotEmpty) ...[
                        Icon(Icons.schedule, size: 14, color: AppTheme.textMuted.withValues(alpha: 0.9)),
                        const SizedBox(width: 4),
                        Text(
                          durationLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                      ],
                      if (durationLabel.isNotEmpty && ratingLabel != null)
                        const SizedBox(width: 14),
                      if (ratingLabel != null) ...[
                        const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 4),
                        Text(
                          ratingLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onBookNow,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.accentPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Book Now'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
