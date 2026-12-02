import 'package:material_ui/material_ui.dart';

import '../core/models/donation/item_donation.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/date_format.dart';
import '../donate/item_category_ui.dart';

/// Shown right after the donor enters the ONG's code and the delivery is
/// confirmed. Pops with true when the donor asks to go back to the home tab.
class DeliveryConfirmedPage extends StatelessWidget {
  const DeliveryConfirmedPage({
    super.key,
    required this.donation,
    required this.ongName,
    required this.ongsHelpedThisMonth,
  });

  final ItemDonation donation;
  final String ongName;
  final int ongsHelpedThisMonth;

  @override
  Widget build(BuildContext context) {
    final deliveredAt = donation.completedAt ?? donation.createdAt;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.navSelectedForeground,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.navSelectedForeground.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.volunteer_activism,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Doação entregue com sucesso!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Obrigado por fazer a diferença para a\n$ongName.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 28),
              _SummaryCard(
                rows: [
                  (Icons.inventory_2_outlined, 'Item', donation.description),
                  (
                    Icons.category_outlined,
                    'Categoria',
                    donation.category.label,
                  ),
                  (
                    Icons.calendar_today_outlined,
                    'Data',
                    formatLongDate(deliveredAt),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _ImpactCard(ongsHelped: ongsHelpedThisMonth),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                icon: const Icon(Icons.home_outlined),
                label: const Text('Voltar para o Início'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.rows});

  final List<(IconData, String, String)> rows;

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'Resumo da Doação',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(rows[i].$1, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  rows[i].$2,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    rows[i].$3,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: i == 0 ? FontWeight.bold : FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE3E8F0)),
            ],
          ],
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({required this.ongsHelped});

  final int ongsHelped;

  @override
  Widget build(BuildContext context) {
    const bodyStyle = TextStyle(
      fontSize: 15,
      height: 1.45,
      color: AppColors.textSecondary,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEBE3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3CDB8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                color: AppColors.onCancelText,
              ),
              SizedBox(width: 8),
              Text(
                'Atualização de Impacto',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5A1E00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              style: bodyStyle,
              children: [
                const TextSpan(text: 'Que incrível! Você já ajudou '),
                TextSpan(
                  text: ongsHelped == 1 ? '1 ONG' : '$ongsHelped ONGs',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onCancelText,
                  ),
                ),
                const TextSpan(
                  text: ' este mês. Seu apoio contínuo transforma vidas.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
