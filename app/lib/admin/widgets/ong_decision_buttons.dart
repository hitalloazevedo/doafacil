import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// "Aprovar" and "Rejeitar" side by side. [idSuffix] keeps the buttons of
/// different cards distinguishable (`approve-<suffix>` / `reject-<suffix>`).
class OngDecisionButtons extends StatelessWidget {
  const OngDecisionButtons({
    super.key,
    required this.onApprove,
    required this.onReject,
    this.idSuffix = '',
    this.approveLabel = 'Aprovar',
    this.rejectLabel = 'Rejeitar',
  });

  final VoidCallback onApprove;
  final VoidCallback onReject;
  final String idSuffix;
  final String approveLabel;
  final String rejectLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const textStyle = TextStyle(fontWeight: FontWeight.bold);

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            key: ValueKey('approve-$idSuffix'),
            onPressed: onApprove,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: AppColors.navSelectedForeground,
              foregroundColor: Colors.white,
              textStyle: textStyle,
              shape: shape,
            ),
            child: Text(approveLabel),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            key: ValueKey('reject-$idSuffix'),
            onPressed: onReject,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              textStyle: textStyle,
              shape: shape,
            ),
            child: Text(rejectLabel),
          ),
        ),
      ],
    );
  }
}
