import '../models/donation/donation.dart';
import '../models/donation/item_donation.dart';
import '../models/donation/monetary_donation.dart';
import '../models/user/ong.dart';

/// In-memory stand-in until donations are persisted by a backend.
class DonationRepository {
  DonationRepository();

  static final shared = DonationRepository();

  // There is no authentication yet, so every donation belongs to this donor.
  static const _currentDonorId = 'current-donor';

  final _itemDonations = <ItemDonation>[];
  final _monetaryDonations = <MonetaryDonation>[];

  List<ItemDonation> get itemDonations => List.unmodifiable(_itemDonations);

  List<MonetaryDonation> get monetaryDonations =>
      List.unmodifiable(_monetaryDonations);

  /// [ongId] is null for an open donation, which has no ONG assigned yet.
  Future<ItemDonation> createItemDonation({
    required String? ongId,
    required ItemDonationCategory category,
    required String description,
  }) async {
    final now = DateTime.now();
    final donation = ItemDonation(
      id: now.microsecondsSinceEpoch.toString(),
      donorId: _currentDonorId,
      ongId: ongId,
      createdAt: now,
      status: DonationStatus.pending,
      category: category,
      description: description,
      completedAt: null,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
    );
    _itemDonations.add(donation);
    return donation;
  }

  /// Records a Pix donation. The Pix key is copied from [ong]; an open
  /// donation (no [ong]) has none until the platform assigns one.
  Future<MonetaryDonation> createMonetaryDonation({
    required Ong? ong,
    required int amountInCents,
  }) async {
    final now = DateTime.now();
    final donation = MonetaryDonation(
      id: now.microsecondsSinceEpoch.toString(),
      donorId: _currentDonorId,
      ongId: ong?.id,
      createdAt: now,
      amountInCents: amountInCents,
      pixKey: ong?.pixKey,
      pixKeyType: ong?.pixKeyType,
    );
    _monetaryDonations.add(donation);
    return donation;
  }
}
