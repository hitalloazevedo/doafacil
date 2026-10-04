import '../models/user/user.dart';

extension UserTypeUi on UserType {
  String get label => switch (this) {
    UserType.donor => 'Doador',
    UserType.ong => 'ONG',
    UserType.admin => 'Administrador',
  };

  String get description => switch (this) {
    UserType.donor => 'Busca ONGs e faz doações.',
    UserType.ong => 'Gerencia a própria organização.',
    UserType.admin => 'Aprova o cadastro de novas ONGs.',
  };
}
