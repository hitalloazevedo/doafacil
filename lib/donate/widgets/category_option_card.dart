import 'package:material_ui/material_ui.dart';

import '../../core/models/donation/item_donation.dart';
import '../../core/theme/app_colors.dart';
import '../item_category_ui.dart';

class CategoryOptionCard extends StatelessWidget {
  const CategoryOptionCard({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ItemDonationCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.navSelectedForeground
        : AppColors.textSecondary;

    return Material(
      color: selected ? const Color(0xFFEAF0FF) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.navSelectedForeground : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 80,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(category.icon, size: 28, color: color),
              const SizedBox(height: 6),
              Text(
                category.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
