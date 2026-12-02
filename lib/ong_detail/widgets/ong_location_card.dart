import 'package:material_ui/material_ui.dart';

import '../../core/models/shared/address.dart';
import '../../core/theme/app_colors.dart';

class OngLocationCard extends StatelessWidget {
  const OngLocationCard({super.key, required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFE3EAE6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: const Center(
            child: Icon(Icons.location_on, size: 40, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${address.street} - ${address.city}, ${address.state}',
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
