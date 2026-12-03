import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

enum OngDonationFilter { active, delivered }

/// Segmented control Ativos / Recebidos. State lives in the parent.
class OngDonationFilterBar extends StatelessWidget {
  const OngDonationFilterBar({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final OngDonationFilter value;
  final ValueChanged<OngDonationFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFDEE9FC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: 'Ativos',
              selected: value == OngDonationFilter.active,
              onTap: () => onChanged(OngDonationFilter.active),
            ),
          ),
          Expanded(
            child: _Segment(
              label: 'Recebidos',
              selected: value == OngDonationFilter.delivered,
              onTap: () => onChanged(OngDonationFilter.delivered),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.surface : Colors.transparent,
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.brand : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
