import '../models/donation/donation.dart';
import '../models/donation/item_donation.dart';

/// A seeded item donation. [confirmationCode] is only set for pending ones and
/// is the code the ONG would hand to the donor on delivery.
class MockItemDonation {
  const MockItemDonation(this.donation, {this.confirmationCode});

  final ItemDonation donation;
  final String? confirmationCode;
}

const mockCurrentDonorId = 'current-donor';

/// Display names for mock donors shown on the ONG "Recebidas" screen.
const mockDonorNames = <String, String>{
  mockCurrentDonorId: 'Você',
  'donor-maria': 'Maria Silva',
  'donor-joao': 'João Souza',
  'donor-ana': 'Ana Costa',
  'donor-pedro': 'Pedro Lima',
};

String donorDisplayName(String donorId) =>
    mockDonorNames[donorId] ?? 'Doador';

/// Donations of the signed-in mock donor plus extras for the mock ONG panel
/// (Prato Cheio). Dated relative to [now] so the history always looks recent.
///
/// Pending ones can be completed with their code: Prato Cheio `A4B2` / `M8K2` /
/// `J2X9`, Mesa Solidária `K7M9`, Amigos de Patas `R5T8`.
List<MockItemDonation> buildMockItemDonations(DateTime now) {
  DateTime ago({int days = 0, int hours = 0}) =>
      now.subtract(Duration(days: days, hours: hours));

  ItemDonation pending({
    required String id,
    required String donorId,
    required String ongId,
    required ItemDonationCategory category,
    required String description,
    required DateTime createdAt,
  }) {
    return ItemDonation(
      id: id,
      donorId: donorId,
      ongId: ongId,
      createdAt: createdAt,
      status: DonationStatus.pending,
      category: category,
      description: description,
      completedAt: null,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
    );
  }

  ItemDonation completed({
    required String id,
    required String donorId,
    required String ongId,
    required ItemDonationCategory category,
    required String description,
    required DateTime createdAt,
    required DateTime completedAt,
  }) {
    return ItemDonation(
      id: id,
      donorId: donorId,
      ongId: ongId,
      createdAt: createdAt,
      status: DonationStatus.completed,
      category: category,
      description: description,
      completedAt: completedAt,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
    );
  }

  return [
    // Donor history (various ONGs).
    MockItemDonation(
      pending(
        id: 'mock-pending-1',
        donorId: mockCurrentDonorId,
        ongId: 'prato-cheio',
        category: ItemDonationCategory.food,
        description: 'Cesta Básica Completa',
        createdAt: ago(hours: 3),
      ),
      confirmationCode: 'A4B2',
    ),
    MockItemDonation(
      pending(
        id: 'mock-pending-2',
        donorId: mockCurrentDonorId,
        ongId: 'mesa-solidaria',
        category: ItemDonationCategory.hygiene,
        description: 'Kit de higiene: sabonetes, escovas e pasta de dente',
        createdAt: ago(days: 1),
      ),
      confirmationCode: 'K7M9',
    ),
    MockItemDonation(
      pending(
        id: 'mock-pending-3',
        donorId: mockCurrentDonorId,
        ongId: 'amigos-de-patas',
        category: ItemDonationCategory.food,
        description: 'Ração para cães (10 kg)',
        createdAt: ago(days: 2),
      ),
      confirmationCode: 'R5T8',
    ),
    MockItemDonation(
      completed(
        id: 'mock-completed-1',
        donorId: mockCurrentDonorId,
        ongId: 'agasalho-acolhedor',
        category: ItemDonationCategory.clothing,
        description: 'Roupas de Inverno',
        createdAt: ago(days: 32),
        completedAt: ago(days: 30),
      ),
    ),
    MockItemDonation(
      completed(
        id: 'mock-completed-2',
        donorId: mockCurrentDonorId,
        ongId: 'espaco-crianca-feliz',
        category: ItemDonationCategory.toys,
        description: 'Brinquedos educativos e jogos de tabuleiro',
        createdAt: ago(days: 61),
        completedAt: ago(days: 58),
      ),
    ),
    MockItemDonation(
      ItemDonation(
        id: 'mock-canceled-1',
        donorId: mockCurrentDonorId,
        ongId: 'amigos-de-patas',
        createdAt: ago(days: 14),
        status: DonationStatus.canceled,
        category: ItemDonationCategory.medicine,
        description: 'Vermífugos e antipulgas',
        completedAt: null,
        canceledAt: ago(days: 13),
        canceledBy: CancelActor.donor,
        cancelReason: 'Mudança de planos',
      ),
    ),

    // Extra pending for Prato Cheio (ONG panel).
    MockItemDonation(
      pending(
        id: 'mock-ong-pending-1',
        donorId: 'donor-maria',
        ongId: 'prato-cheio',
        category: ItemDonationCategory.clothing,
        description: 'Roupas de Inverno',
        createdAt: ago(hours: 5),
      ),
      confirmationCode: 'M8K2',
    ),
    MockItemDonation(
      pending(
        id: 'mock-ong-pending-2',
        donorId: 'donor-joao',
        ongId: 'prato-cheio',
        category: ItemDonationCategory.food,
        description: 'Alimentos Não Perecíveis',
        createdAt: ago(days: 1, hours: 4),
      ),
      confirmationCode: 'J2X9',
    ),

    // Completed this month for Prato Cheio.
    MockItemDonation(
      completed(
        id: 'mock-ong-completed-1',
        donorId: 'donor-ana',
        ongId: 'prato-cheio',
        category: ItemDonationCategory.food,
        description: 'Cesta básica e arroz',
        createdAt: ago(days: 8),
        completedAt: ago(days: 7),
      ),
    ),
    MockItemDonation(
      completed(
        id: 'mock-ong-completed-2',
        donorId: 'donor-pedro',
        ongId: 'prato-cheio',
        category: ItemDonationCategory.hygiene,
        description: 'Kit higiene familiar',
        createdAt: ago(days: 12),
        completedAt: ago(days: 10),
      ),
    ),
    MockItemDonation(
      completed(
        id: 'mock-ong-completed-3',
        donorId: 'donor-maria',
        ongId: 'prato-cheio',
        category: ItemDonationCategory.food,
        description: 'Óleo e feijão',
        createdAt: ago(days: 20),
        completedAt: ago(days: 18),
      ),
    ),
  ];
}
