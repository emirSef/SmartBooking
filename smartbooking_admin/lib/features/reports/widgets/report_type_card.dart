import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/report_models.dart';

class ReportTypeCard extends StatelessWidget {
  const ReportTypeCard({
    super.key,
    required this.type,
    required this.isActive,
    required this.isBusy,
    required this.onView,
    this.onDownloadPdf,
  });

  final ReportType type;
  final bool isActive;
  final bool isBusy;
  final VoidCallback onView;
  final VoidCallback? onDownloadPdf;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isActive ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
          width: isActive ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(type.icon, color: AppTheme.primaryBlue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    type.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              type.description,
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            Tooltip(
              message: 'View ${type.title}',
              child: FilledButton.icon(
                onPressed: isBusy ? null : onView,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('View report'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            if (onDownloadPdf != null) ...[
              const SizedBox(height: 8),
              Tooltip(
                message:
                    'Download ${type == ReportType.appointments ? 'Appointments' : 'Revenue'} PDF',
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : onDownloadPdf,
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Download PDF'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
