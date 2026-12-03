import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class LockedField extends StatelessWidget {
  const LockedField({
    super.key,
    required this.label,
    required this.value,
    this.helper,
    this.icon = Icons.lock_outline,
    this.highlighted = true,
  });

  final String label;
  final String value;
  final String? helper;
  final IconData icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: highlighted ? const Color(0xFFEFF3FF) : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: highlighted ? const Color(0xFFD5DEF3) : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textTertiary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: highlighted
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 4),
          Text(
            helper!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
