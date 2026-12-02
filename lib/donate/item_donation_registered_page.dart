import 'package:material_ui/material_ui.dart';

import '../core/models/donation/item_donation.dart';
import '../core/models/shared/cause.dart';
import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/whatsapp.dart';
import 'item_category_ui.dart';

/// Where the donor goes after the intention is registered. The values are the
/// donor's bottom-nav tab indexes.
const registeredGoHomeTab = 0;
const registeredGoDonationsTab = 2;

/// Confirmation shown right after an item donation intention is registered.
/// Pops with the tab index the donor chose to go to, or null if they just
/// went back.
class ItemDonationRegisteredPage extends StatelessWidget {
  const ItemDonationRegisteredPage({
    super.key,
    required this.donation,
    required this.ong,
  });

  final ItemDonation donation;
  final Ong ong;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE3E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE5EDFF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.how_to_reg,
                      size: 30,
                      color: AppColors.brand,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Sua intenção de doação foi registrada!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    height: 1.25,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Obrigado pelo seu compromisso. A ONG foi notificada e '
                  'aguarda o seu contato para organizar a entrega.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                _SummaryCard(donation: donation, ong: ong),
                const SizedBox(height: 16),
                const _NextStepsCard(),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () =>
                      copyWhatsAppNumber(context, ong.whatsappNumber),
                  icon: const Icon(Icons.chat),
                  label: const Text('Conversar via WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: AppColors.navSelectedForeground,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(registeredGoDonationsTab),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: const Color(0xFF9D4300),
                    side: const BorderSide(color: Color(0xFF9D4300)),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Ir para Minhas Doações'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(registeredGoHomeTab),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: const Text('Voltar para Início'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.donation, required this.ong});

  final ItemDonation donation;
  final Ong ong;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 13, color: AppColors.textSecondary);
    const valueStyle = TextStyle(
      fontSize: 15,
      height: 1.3,
      color: AppColors.textPrimary,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5DEF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Destino', style: labelStyle),
                    const SizedBox(height: 2),
                    Text(
                      ong.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE6FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  ong.causes.contains(Cause.animals)
                      ? Icons.pets
                      : Icons.volunteer_activism,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFD5DEF3)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Categoria', style: labelStyle),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          donation.category.icon,
                          size: 18,
                          color: AppColors.brand,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            donation.category.label,
                            style: valueStyle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Item', style: labelStyle),
                    const SizedBox(height: 4),
                    Text(donation.description, style: valueStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextStepsCard extends StatelessWidget {
  const _NextStepsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD5DEF3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 22, color: AppColors.onCancelText),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próximos passos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Combine a entrega pelo WhatsApp. Ao entregar, peça o '
                  'código à ONG e confirme na aba "Minhas Doações" para '
                  'finalizar o processo.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: AppColors.textSecondary,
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
