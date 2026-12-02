import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class CategoryToggleChip extends StatelessWidget {
  const CategoryToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.navSelectedForeground.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.navSelectedForeground
                : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected
                ? AppColors.navSelectedForeground
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
