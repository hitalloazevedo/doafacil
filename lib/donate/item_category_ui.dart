import 'package:material_ui/material_ui.dart';

import '../core/models/donation/item_donation.dart';

extension ItemDonationCategoryUi on ItemDonationCategory {
  String get label => switch (this) {
    ItemDonationCategory.food => 'Alimentos',
    ItemDonationCategory.clothing => 'Roupas',
    ItemDonationCategory.hygiene => 'Higiene',
    ItemDonationCategory.toys => 'Brinquedos',
    ItemDonationCategory.medicine => 'Medicamentos',
    ItemDonationCategory.other => 'Outros',
  };

  IconData get icon => switch (this) {
    ItemDonationCategory.food => Icons.restaurant,
    ItemDonationCategory.clothing => Icons.checkroom,
    ItemDonationCategory.hygiene => Icons.clean_hands_outlined,
    ItemDonationCategory.toys => Icons.toys_outlined,
    ItemDonationCategory.medicine => Icons.medication_outlined,
    ItemDonationCategory.other => Icons.inventory_2_outlined,
  };
}
