import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class DonateActionsBar extends StatelessWidget {
  const DonateActionsBar({
    super.key,
    required this.onDonateItem,
    required this.onDonateMoney,
  });

  final VoidCallback onDonateItem;
  final VoidCallback onDonateMoney;

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onDonateItem,
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Doar Item'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppColors.onCancelText,
                side: const BorderSide(color: AppColors.onCancelText),
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: shape,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onDonateMoney,
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Doar Dinheiro'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: AppColors.navSelectedForeground,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                shape: shape,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
