import 'package:flutter/material.dart';

import '../../../shared/widgets/app_ui.dart';
import '../models/booking_models.dart';

class BookingsFilterChips extends StatelessWidget {
  const BookingsFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final BookingsFilter selected;
  final ValueChanged<BookingsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppFilterChipRow(
      labels: BookingsFilter.values.map((filter) => filter.label).toList(),
      selectedIndex: BookingsFilter.values.indexOf(selected),
      onSelected: (index) => onSelected(BookingsFilter.values[index]),
    );
  }
}
