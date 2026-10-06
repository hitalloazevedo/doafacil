import '../models/donation/donation.dart';
import '../models/donation/item_donation.dart';

/// A seeded item donation. [confirmationCode] is only set for pending ones and
/// is the code the ONG would hand to the donor on delivery.
class MockItemDonation {
  const MockItemDonation(this.donation, {this.confirmationCode});

  final ItemDonation donation;
  final String? confirmationCode;
}

const _mockDonorId = 'current-donor';

/// Donations of the signed-in mock donor, dated relative to [now] so the
/// history always looks recent. They refer to ONGs in assets/data/ongs.json.
///
/// Pending ones can be completed with their code: Prato Cheio `A4B2`, Mesa
/// Solidária `K7M9`, Amigos de Patas `R5T8`.
List<MockItemDonation> buildMockItemDonations(DateTime now) {
  DateTime ago({int days = 0, int hours = 0}) =>
      now.subtract(Duration(days: days, hours: hours));

  ItemDonation pending({
    required String id,
    required String ongId,
    required ItemDonationCategory category,
    required String description,
    required DateTime createdAt,
  }) {
    return ItemDonation(
      id: id,
      donorId: _mockDonorId,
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

  return [
    // Waiting for delivery.
    MockItemDonation(
      pending(
        id: 'mock-pending-1',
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
        ongId: 'amigos-de-patas',
        category: ItemDonationCategory.food,
        description: 'Ração para cães (10 kg)',
        createdAt: ago(days: 2),
      ),
      confirmationCode: 'R5T8',
    ),
    // Delivered.
    MockItemDonation(
      ItemDonation(
        id: 'mock-completed-1',
        donorId: _mockDonorId,
        ongId: 'agasalho-acolhedor',
        createdAt: ago(days: 32),
        status: DonationStatus.completed,
        category: ItemDonationCategory.clothing,
        description: 'Roupas de Inverno',
        completedAt: ago(days: 30),
        canceledAt: null,
        canceledBy: null,
        cancelReason: null,
      ),
    ),
    MockItemDonation(
      ItemDonation(
        id: 'mock-completed-2',
        donorId: _mockDonorId,
        ongId: 'espaco-crianca-feliz',
        createdAt: ago(days: 61),
        status: DonationStatus.completed,
        category: ItemDonationCategory.toys,
        description: 'Brinquedos educativos e jogos de tabuleiro',
        completedAt: ago(days: 58),
        canceledAt: null,
        canceledBy: null,
        cancelReason: null,
      ),
    ),
    // Canceled by the donor.
    MockItemDonation(
      ItemDonation(
        id: 'mock-canceled-1',
        donorId: _mockDonorId,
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
  ];
}
