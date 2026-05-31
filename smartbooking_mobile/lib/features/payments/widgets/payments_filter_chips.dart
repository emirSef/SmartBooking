import 'package:flutter/material.dart';

import '../../../shared/widgets/app_ui.dart';
import '../models/payment_models.dart';

class PaymentsFilterChips extends StatelessWidget {
  const PaymentsFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PaymentsFilter selected;
  final ValueChanged<PaymentsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppFilterChipRow(
      labels: PaymentsFilter.values.map((filter) => filter.label).toList(),
      selectedIndex: PaymentsFilter.values.indexOf(selected),
      onSelected: (index) => onSelected(PaymentsFilter.values[index]),
    );
  }
}
