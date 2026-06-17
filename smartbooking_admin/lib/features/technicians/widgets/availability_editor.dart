import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/technician_models.dart';

class AvailabilityEditor extends StatelessWidget {
  const AvailabilityEditor({
    super.key,
    required this.windows,
    required this.onChanged,
  });

  final List<AvailabilityWindow> windows;
  final ValueChanged<List<AvailabilityWindow>> onChanged;

  Future<void> _pickTime(
    BuildContext context, {
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );

    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      onSelected(formatted);
    }
  }

  void _updateWindow(int index, AvailabilityWindow window) {
    final next = [...windows];
    next[index] = window;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Weekly availability',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Enable at least one day with a valid time range.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
        ),
        const SizedBox(height: 12),
        ...List.generate(windows.length, (index) {
          final window = windows[index];
          final label = AvailabilityWindow.dayLabels[window.dayOfWeek] ?? 'Day $index';

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderLight),
                borderRadius: BorderRadius.circular(10),
                color: window.isAvailable
                    ? AppTheme.primaryBlue.withValues(alpha: 0.03)
                    : AppTheme.surface,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(label, style: const TextStyle(fontSize: 13)),
                      value: window.isAvailable,
                      onChanged: (value) {
                        _updateWindow(index, window.copyWith(isAvailable: value ?? false));
                      },
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: !window.isAvailable
                          ? null
                          : () => _pickTime(
                                context,
                                current: window.startTime,
                                onSelected: (value) =>
                                    _updateWindow(index, window.copyWith(startTime: value)),
                              ),
                      child: Text('Start ${window.startTime}'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: !window.isAvailable
                          ? null
                          : () => _pickTime(
                                context,
                                current: window.endTime,
                                onSelected: (value) =>
                                    _updateWindow(index, window.copyWith(endTime: value)),
                              ),
                      child: Text('End ${window.endTime}'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
