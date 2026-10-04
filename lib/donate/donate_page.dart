import 'package:flutter/material.dart';

import '../core/theme/app_button_styles.dart';
import '../core/theme/app_colors.dart';
import 'item_donation_page.dart';
import 'pix_donation_page.dart';

class DonatePage extends StatelessWidget {
  const DonatePage({super.key});

  void _handlePixDonation(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PixDonationPage()));
  }

  void _handleItemDonation(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ItemDonationPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Como você quer doar?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _handlePixDonation(context),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Doação Pix'),
            style: AppButtonStyles.primary,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _handleItemDonation(context),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Doação de Item'),
            style: AppButtonStyles.outlined,
          ),
        ],
      ),
    );
  }
}
