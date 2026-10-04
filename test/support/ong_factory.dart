import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';

Ong buildOng({
  required String id,
  required String name,
  RegistrationStatus status = RegistrationStatus.pending,
}) {
  return Ong(
    id: id,
    email: '$id@example.org',
    name: name,
    taxID: '12.345.678/0001-90',
    address: Address(
      street: 'Rua Teste, 1',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13000-000',
    ),
    causes: const [Cause.health],
    acceptedCategories: const [ItemDonationCategory.medicine],
    description: 'Descrição de $name',
    coverImageUrl: 'https://example.org/cover.png',
    registrationStatus: status,
    whatsappNumber: '+5519999990000',
    pixKey: '$id-pix',
    pixKeyType: PixKeyType.random,
    featured: false,
  );
}
