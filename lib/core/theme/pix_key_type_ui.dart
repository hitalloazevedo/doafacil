import '../models/shared/pix_key_type.dart';

extension PixKeyTypeUi on PixKeyType {
  String get label => switch (this) {
    PixKeyType.cpf => 'CPF',
    PixKeyType.cnpj => 'CNPJ',
    PixKeyType.email => 'E-mail',
    PixKeyType.phone => 'Telefone',
    PixKeyType.random => 'Chave aleatória',
  };
}
