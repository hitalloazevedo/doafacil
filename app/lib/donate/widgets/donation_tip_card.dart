import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class DonationTipCard extends StatelessWidget {
  const DonationTipCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5DEF3)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb,
                color: AppColors.navSelectedForeground,
                size: 22,
              ),
              SizedBox(width: 8),
              Text(
                'Dica para sua doação',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
              children: [
                TextSpan(
                  text: 'Combine a entrega via WhatsApp. Ao finalizar, use o ',
                ),
                TextSpan(
                  text: 'código da ONG',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(text: ' em '),
                TextSpan(
                  text: 'Minhas Doações',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                TextSpan(text: ' para confirmar sua ação.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
