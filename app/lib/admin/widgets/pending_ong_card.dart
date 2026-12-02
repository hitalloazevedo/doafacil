import 'package:material_ui/material_ui.dart';

import '../../core/models/user/ong.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/cause_ui.dart';
import '../../core/widgets/cause_tag.dart';
import '../../donate/item_category_ui.dart';
import 'ong_decision_buttons.dart';

class PendingOngCard extends StatelessWidget {
  const PendingOngCard({
    super.key,
    required this.ong,
    this.onApprove,
    this.onReject,
    required this.onTap,
  });

  final Ong ong;

  /// Approve/reject actions. When either is null the decision buttons are
  /// hidden — e.g. for ONGs already approved or rejected.
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ong.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'CNPJ ${ong.taxID}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                ong.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.location_on_outlined,
                text:
                    '${ong.address.street} - ${ong.address.city}, '
                    '${ong.address.state}',
              ),
              _InfoRow(icon: Icons.mail_outline, text: ong.email),
              _InfoRow(icon: Icons.phone_outlined, text: ong.whatsappNumber),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final cause in ong.causes) CauseTag(label: cause.label),
                  for (final category in ong.acceptedCategories)
                    CauseTag(label: category.label, icon: category.icon),
                ],
              ),
              if (onApprove != null && onReject != null) ...[
                const SizedBox(height: 16),
                OngDecisionButtons(
                  idSuffix: ong.id,
                  onApprove: onApprove!,
                  onReject: onReject!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textTertiary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
