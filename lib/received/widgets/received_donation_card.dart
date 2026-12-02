import 'package:material_ui/material_ui.dart';

import '../../core/models/donation/donation.dart';
import '../../core/models/donation/item_donation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/initials.dart';
import '../../donate/item_category_ui.dart';

/// Formats a 4-character confirmation code as `AB-CD`; other lengths unchanged.
String formatConfirmationCode(String code) {
  if (code.length == 4) return '${code.substring(0, 2)}-${code.substring(2)}';
  return code;
}

class ReceivedDonationCard extends StatelessWidget {
  const ReceivedDonationCard({
    super.key,
    required this.donation,
    required this.donorName,
    this.confirmationCode,
    this.onCancel,
    this.onWhatsApp,
  });

  final ItemDonation donation;
  final String donorName;
  final String? confirmationCode;
  final VoidCallback? onCancel;
  final VoidCallback? onWhatsApp;

  bool get _isPending => donation.status == DonationStatus.pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: const Color(0x80EFF4FF),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFD0DBED),
                  child: Text(
                    initialsOf(donorName),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donorName.isEmpty ? 'Doador' : donorName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            donation.category.icon,
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              donation.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _Badge(pending: _isPending),
              ],
            ),
          ),
          if (_isPending)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (confirmationCode != null) ...[
                    const Text(
                      'Código de Confirmação',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6EEFF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        formatConfirmationCode(confirmationCode!),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          fontFamily: 'monospace',
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Forneça este código ao doador no momento da coleta.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (onWhatsApp != null || onCancel != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (onWhatsApp != null)
                          TextButton.icon(
                            onPressed: onWhatsApp,
                            icon: const Icon(Icons.chat_outlined, size: 16),
                            label: const Text('Contato do doador'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.brand,
                            ),
                          ),
                        if (onCancel != null)
                          TextButton(
                            onPressed: onCancel,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            child: const Text('Cancelar coleta'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Recebido em ${formatDate(donation.completedAt ?? donation.createdAt)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.pending});

  final bool pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: pending
            ? AppColors.onCancelText.withValues(alpha: 0.1)
            : AppColors.navSelectedBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        pending ? 'Aguardando' : 'Recebido',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: pending ? AppColors.cancel : AppColors.brand,
        ),
      ),
    );
  }
}
