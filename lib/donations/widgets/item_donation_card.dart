import 'package:material_ui/material_ui.dart';

import '../../core/data_providers/donation_data_provider.dart';
import '../../core/models/donation/donation.dart';
import '../../core/models/donation/item_donation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_format.dart';
import '../../donate/item_category_ui.dart';
import 'donation_status_badge.dart';

class ItemDonationCard extends StatefulWidget {
  const ItemDonationCard({
    super.key,
    required this.donation,
    required this.ongName,
    required this.onConfirmCode,
    required this.onCancel,
    required this.onWhatsApp,
    this.onEdit,
  });

  final ItemDonation donation;
  final String ongName;
  final Future<DeliveryCodeResult> Function(String code) onConfirmCode;
  final VoidCallback onCancel;
  final VoidCallback onWhatsApp;
  final VoidCallback? onEdit;

  @override
  State<ItemDonationCard> createState() => _ItemDonationCardState();
}

class _ItemDonationCardState extends State<ItemDonationCard> {
  final _codeController = TextEditingController();
  String? _codeError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final result = await widget.onConfirmCode(_codeController.text);
    if (!mounted) return;
    setState(() {
      _codeError = switch (result) {
        DeliveryCodeResult.confirmed => null,
        DeliveryCodeResult.wrongCode => 'Código incorreto.',
        DeliveryCodeResult.expired => 'Este código expirou.',
        DeliveryCodeResult.tooManyAttempts =>
          'Muitas tentativas. Fale com a ONG.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final donation = widget.donation;
    final isPending = donation.status == DonationStatus.pending;
    final textColor = isPending
        ? AppColors.textPrimary
        : AppColors.textTertiary;

    final (icon, dateText) = switch (donation.status) {
      DonationStatus.pending => (
        Icons.calendar_today_outlined,
        'Solicitada em ${formatDate(donation.createdAt)}',
      ),
      DonationStatus.completed => (
        Icons.check_circle,
        'Entregue em ${formatDate(donation.completedAt ?? donation.createdAt)}',
      ),
      DonationStatus.canceled => (
        Icons.cancel_outlined,
        'Cancelada em ${formatDate(donation.canceledAt ?? donation.createdAt)}',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9F5EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  donation.category.icon,
                  color: AppColors.brand,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donation.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${donation.category.label} • Para: ${widget.ongName}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isPending ? AppColors.textSecondary : textColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DonationStatusBadge(status: donation.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dateText,
                  style: TextStyle(
                    fontSize: 14,
                    color: isPending ? AppColors.textSecondary : textColor,
                  ),
                ),
              ),
              if (isPending && widget.onEdit != null)
                TextButton.icon(
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Editar'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 14),
            _ConfirmationBox(
              controller: _codeController,
              errorText: _codeError,
              onChanged: (_) => setState(() => _codeError = null),
              onConfirm: _codeController.text.trim().isEmpty ? null : _confirm,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onWhatsApp,
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ConfirmationBox extends StatelessWidget {
  const _ConfirmationBox({
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.onConfirm,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5DEF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Código de Confirmação da ONG:',
            style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Ex: A4B2',
                    filled: true,
                    fillColor: AppColors.surface,
                    errorText: errorText,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navSelectedForeground,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.navSelectedForeground
                        .withValues(alpha: 0.5),
                    disabledForegroundColor: Colors.white,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Confirmar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
