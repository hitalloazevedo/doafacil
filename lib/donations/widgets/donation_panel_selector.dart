import 'package:flutter/material.dart';

import '../../core/models/donation.dart';
import '../../core/theme/app_colors.dart';

/// Switch reutilizável entre painéis de doação (Itens / Dinheiro).
/// O estado fica no pai; [onChanged] devolve o valor selecionado para
/// outro componente atualizar a lista/conteúdo.
class DonationPanelSelector extends StatelessWidget {
  const DonationPanelSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DonationType value;
  final ValueChanged<DonationType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PanelTab(
            label: 'Itens',
            selected: value == DonationType.items,
            onTap: () => onChanged(DonationType.items),
          ),
        ),
        Expanded(
          child: _PanelTab(
            label: 'Dinheiro',
            selected: value == DonationType.money,
            onTap: () => onChanged(DonationType.money),
          ),
        ),
      ],
    );
  }
}

class _PanelTab extends StatelessWidget {
  const _PanelTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 3 : 1,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? AppColors.primary : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}
