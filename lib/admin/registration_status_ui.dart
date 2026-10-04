import '../core/models/user/ong.dart';

extension RegistrationStatusUi on RegistrationStatus {
  String get label => switch (this) {
    RegistrationStatus.pending => 'Pendente',
    RegistrationStatus.approved => 'Aprovada',
    RegistrationStatus.rejected => 'Rejeitada',
  };
}
