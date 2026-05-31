import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/home_models.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.onTap,
  });

  final HomeCategory category;
  final VoidCallback onTap;

  static IconData iconFor(String key) {
    switch (key) {
      case 'diagnostics':
        return Icons.search_rounded;
      case 'repair':
        return Icons.home_repair_service_outlined;
      case 'installation':
        return Icons.inventory_2_outlined;
      case 'network':
        return Icons.router_outlined;
      case 'maintenance':
        return Icons.cleaning_services_outlined;
      case 'screen':
        return Icons.smartphone_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderLight),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                iconFor(category.icon),
                color: AppTheme.primaryBlue,
                size: 22,
              ),
              const SizedBox(height: 8),
              Text(
                category.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
