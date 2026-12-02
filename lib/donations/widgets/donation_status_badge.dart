import 'package:material_ui/material_ui.dart';

import '../../core/models/donation/donation.dart';
import '../../core/theme/app_colors.dart';

class DonationStatusBadge extends StatelessWidget {
  const DonationStatusBadge({super.key, required this.status});

  final DonationStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      DonationStatus.pending => (
        'Aguardando Coleta',
        const Color(0xFFFFDBCB),
        const Color(0xFF5A1E00),
      ),
      DonationStatus.completed => (
        'Concluída',
        const Color(0xFF6FCFA8),
        Colors.white,
      ),
      DonationStatus.canceled => (
        'Cancelada',
        const Color(0xFFFBE0E0),
        AppColors.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
