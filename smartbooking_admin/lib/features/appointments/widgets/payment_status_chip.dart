import 'package:flutter/material.dart';

import '../../../shared/widgets/status_chip.dart';

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({
    super.key,
    required this.statusName,
  });

  final String? statusName;

  @override
  Widget build(BuildContext context) {
    final label = statusName?.trim().isNotEmpty == true ? statusName! : 'N/A';
    final lower = label.toLowerCase();

    if (lower == 'n/a' || lower == '—') {
      return const StatusChip(label: 'N/A', variant: StatusChipVariant.neutral);
    }
    if (lower.contains('paid') && !lower.contains('unpaid')) {
      return StatusChip(label: label, variant: StatusChipVariant.success);
    }
    if (lower.contains('unpaid') || lower.contains('pending')) {
      return StatusChip(label: label, variant: StatusChipVariant.warning);
    }
    if (lower.contains('refund')) {
      return StatusChip(label: label, variant: StatusChipVariant.info);
    }
    if (lower.contains('fail')) {
      return StatusChip(label: label, variant: StatusChipVariant.danger);
    }
    return StatusChip(label: label, variant: StatusChipVariant.neutral);
  }
}
