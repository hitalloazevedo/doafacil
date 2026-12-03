import 'package:material_ui/material_ui.dart';

import '../core/models/user/ong.dart';
import '../core/theme/app_colors.dart';

enum OngDecision { approve, reject }

extension OngDecisionUi on OngDecision {
  RegistrationStatus get targetStatus => switch (this) {
    OngDecision.approve => RegistrationStatus.approved,
    OngDecision.reject => RegistrationStatus.rejected,
  };

  String _title() => switch (this) {
    OngDecision.approve => 'Aprovar ONG?',
    OngDecision.reject => 'Rejeitar cadastro?',
  };

  String _message(Ong ong) {
    final wasApproved = ong.registrationStatus == RegistrationStatus.approved;
    final wasRejected = ong.registrationStatus == RegistrationStatus.rejected;
    return switch (this) {
      OngDecision.approve when wasRejected =>
        'O cadastro de ${ong.name} será reaprovado e a ONG voltará a aparecer '
            'na busca e poderá receber doações.',
      OngDecision.approve =>
        '${ong.name} passará a aparecer na busca e poderá receber doações.',
      OngDecision.reject when wasApproved =>
        'A aprovação de ${ong.name} será revertida: a ONG deixará de aparecer '
            'na busca e de receber doações.',
      OngDecision.reject =>
        'O cadastro de ${ong.name} será rejeitado e a ONG não aparecerá na '
            'busca.',
    };
  }

  String resultMessage(Ong ong) => switch (this) {
    OngDecision.approve => '${ong.name} aprovada',
    OngDecision.reject => '${ong.name} rejeitada',
  };
}

/// Asks the admin to confirm [decision] on [ong]. Resolves to true only if
/// they do.
Future<bool> confirmOngDecision(
  BuildContext context,
  Ong ong,
  OngDecision decision,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(decision._title()),
      content: Text(decision._message(ong)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: decision == OngDecision.reject
              ? TextButton.styleFrom(foregroundColor: AppColors.error)
              : null,
          child: const Text('Confirmar'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
