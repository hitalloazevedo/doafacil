import '../models/shared/cause.dart';

extension CauseUi on Cause {
  String get label => switch (this) {
    Cause.animals => 'Animais',
    Cause.hunger => 'Combate à Fome',
    Cause.homelessness => 'Situação de Rua',
    Cause.children => 'Crianças',
    Cause.education => 'Educação',
    Cause.health => 'Saúde',
  };
}
