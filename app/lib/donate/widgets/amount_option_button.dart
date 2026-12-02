import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class AmountOptionButton extends StatelessWidget {
  const AmountOptionButton({
    super.key,
    required this.amountInCents,
    required this.selected,
    required this.onTap,
  });

  final int amountInCents;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFD9F5EA) : const Color(0xFFEFF3FF),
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
          height: 52,
          alignment: Alignment.center,
          child: Text(
            // Preset amounts are whole reais, shown without the cents.
            'R\$ ${amountInCents ~/ 100}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
