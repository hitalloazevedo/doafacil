import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

class OngSummaryCards extends StatelessWidget {
  const OngSummaryCards({
    super.key,
    required this.totalCompleted,
    required this.pendingItems,
    required this.receivedThisMonth,
  });

  final int totalCompleted;
  final int pendingItems;
  final int receivedThisMonth;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SummaryCard(
          background: AppColors.brand,
          label: 'Total de Doações Concluídas',
          labelColor: Colors.white.withValues(alpha: 0.85),
          value: '$totalCompleted',
          valueColor: Colors.white,
          trailingIcon: Icons.volunteer_activism_outlined,
          trailingIconColor: Colors.white.withValues(alpha: 0.25),
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          background: AppColors.surface,
          bordered: true,
          label: 'Itens Aguardando Coleta',
          value: '$pendingItems',
          footerIcon: Icons.inventory_2_outlined,
          footerIconColor: AppColors.onCancelText,
          footer: pendingItems == 1
              ? '1 entrega pendente de código'
              : '$pendingItems entregas pendentes de código',
          footerColor: AppColors.onCancelText,
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          background: AppColors.surface,
          bordered: true,
          label: 'Doações Recebidas (Mês Atual)',
          value: '$receivedThisMonth',
          footerIcon: Icons.check_circle_outline,
          footerIconColor: AppColors.brand,
          footer: 'Confirmadas neste mês',
          footerColor: AppColors.brand,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.background,
    required this.label,
    required this.value,
    this.labelColor = AppColors.textSecondary,
    this.valueColor = AppColors.textPrimary,
    this.bordered = false,
    this.trailingIcon,
    this.trailingIconColor,
    this.footer,
    this.footerIcon,
    this.footerIconColor,
    this.footerColor,
  });

  final Color background;
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;
  final bool bordered;
  final IconData? trailingIcon;
  final Color? trailingIconColor;
  final String? footer;
  final IconData? footerIcon;
  final Color? footerIconColor;
  final Color? footerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 110),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: bordered ? Border.all(color: AppColors.border) : null,
        boxShadow: bordered
            ? [
                BoxShadow(
                  color: AppColors.textPrimary.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          if (trailingIcon != null)
            Positioned(
              right: -8,
              bottom: -8,
              child: Icon(trailingIcon, size: 56, color: trailingIconColor),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 14, color: labelColor)),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
              if (footer != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (footerIcon != null) ...[
                      Icon(footerIcon, size: 14, color: footerIconColor),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        footer!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: footerColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
