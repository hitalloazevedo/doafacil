import '../models/donation.dart';
import '../models/ong.dart';
import '../models/person.dart';

class DonationRepository {
  const DonationRepository();

  Future<List<Donation>> fetchDonations() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _mockDonations;
  }
}

const _sender = Person(
  id: 'user-1',
  name: 'Doador',
  documentID: '00000000000',
  numberOfDonation: 2,
);

final _mockDonations = [
  Donation(
    id: '1',
    title: 'Cesta Básica Completa',
    type: DonationType.items,
    status: DonationStatus.awaitingCollection,
    launchDate: DateTime(2023, 5, 12),
    recipientOng: const Ong(
      id: 'ong-1',
      name: 'Associação Lar de Esperança',
      description: 'Acolhimento e assistência social.',
      causes: ['Assistência Social'],
    ),
    senderUser: _sender,
    scheduledLabel: 'Hoje, 14:00 - 16:00',
  ),
  Donation(
    id: '2',
    title: 'Roupas de Inverno',
    type: DonationType.items,
    status: DonationStatus.completed,
    launchDate: DateTime(2023, 5, 1),
    recipientOng: const Ong(
      id: 'ong-2',
      name: 'Casa do Caminho',
      description: 'Apoio a famílias em vulnerabilidade.',
      causes: ['Moradia'],
    ),
    senderUser: _sender,
    deliveredAt: DateTime(2023, 5, 10),
  ),
  Donation(
    id: '3',
    title: 'Doação de R\$ 50,00',
    type: DonationType.money,
    status: DonationStatus.completed,
    launchDate: DateTime(2023, 4, 20),
    recipientOng: const Ong(
      id: 'ong-3',
      name: 'Instituto Viva Bem',
      description: 'Saúde e bem-estar comunitário.',
      causes: ['Saúde'],
    ),
    senderUser: _sender,
    deliveredAt: DateTime(2023, 4, 20),
  ),
];
