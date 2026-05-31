import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: onTap ??
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Service search coming soon.')),
            );
          },
      decoration: InputDecoration(
        hintText: 'Search services...',
        hintStyle: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.9)),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(Icons.search, color: AppTheme.textMuted.withValues(alpha: 0.9)),
        suffixIcon: IconButton(
          onPressed: onTap,
          icon: Icon(Icons.tune_rounded, color: AppTheme.textMuted.withValues(alpha: 0.9)),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
        ),
      ),
    );
  }
}
