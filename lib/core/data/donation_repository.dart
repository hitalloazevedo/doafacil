import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/donation/delivery_confirmation.dart';
import '../models/donation/donation.dart';
import '../models/donation/item_donation.dart';
import 'mock_donations.dart';

enum DeliveryCodeResult { confirmed, wrongCode, expired, tooManyAttempts }

/// Snapshot of item-donation counters for an ONG panel.
class OngDonationStats {
  const OngDonationStats({
    required this.pendingCount,
    required this.completedThisMonth,
  });

  final int pendingCount;
  final int completedThisMonth;
}

/// In-memory stand-in until donations are persisted by a backend. Notifies
/// listeners whenever a donation is created or changes.
class DonationRepository extends ChangeNotifier {
  DonationRepository({
    DateTime Function()? clock,
    String Function()? newCode,
    List<MockItemDonation> seed = const [],
  }) : _clock = clock ?? DateTime.now,
       _newCode = newCode ?? _randomCode {
    for (final mock in seed) {
      _itemDonations.add(mock.donation);
      final code = mock.confirmationCode;
      if (code != null) {
        _plainCodes[mock.donation.id] = code.toUpperCase();
        _confirmations[mock.donation.id] = DeliveryConfirmation(
          donationId: mock.donation.id,
          codeHash: _hash(code),
          expiresAt: mock.donation.createdAt.add(_codeValidity),
          failedAttempts: 0,
          createdAt: mock.donation.createdAt,
        );
      }
    }
  }

  /// The app-wide repository, pre-filled with mock history until donations are
  /// persisted by a backend.
  static final shared = DonationRepository(
    seed: buildMockItemDonations(DateTime.now()),
  );

  // There is no authentication yet, so every donation belongs to this donor.
  static const _currentDonorId = mockCurrentDonorId;

  static const maxFailedAttempts = 5;
  static const _codeValidity = Duration(days: 7);

  /// Placeholder monthly Pix total (cents) until money donations are tracked.
  static const mockMonthlyPixCents = 425000;

  final DateTime Function() _clock;
  final String Function() _newCode;

  final _itemDonations = <ItemDonation>[];
  final _confirmations = <String, DeliveryConfirmation>{};
  final _plainCodes = <String, String>{};

  List<ItemDonation> get itemDonations => List.unmodifiable(_itemDonations);

  /// Donations of the mock signed-in donor (donor history screen).
  List<ItemDonation> get currentDonorItemDonations => [
    for (final donation in _itemDonations)
      if (donation.donorId == _currentDonorId) donation,
  ];

  /// Plain confirmation code for the ONG panel; null if already used/expired.
  String? confirmationCodeFor(String donationId) => _plainCodes[donationId];

  List<ItemDonation> itemDonationsForOng(String ongId) {
    return [
      for (final donation in _itemDonations)
        if (donation.ongId == ongId) donation,
    ];
  }

  int pendingCountForOng(String ongId) {
    return itemDonationsForOng(ongId)
        .where((d) => d.status == DonationStatus.pending)
        .length;
  }

  int completedInMonthForOng(String ongId, DateTime reference) {
    return itemDonationsForOng(ongId).where((d) {
      final at = d.completedAt;
      return d.status == DonationStatus.completed &&
          at != null &&
          at.year == reference.year &&
          at.month == reference.month;
    }).length;
  }

  OngDonationStats statsForOng(String ongId, DateTime reference) {
    return OngDonationStats(
      pendingCount: pendingCountForOng(ongId),
      completedThisMonth: completedInMonthForOng(ongId, reference),
    );
  }

  /// Display name for the ONG panel; falls back to "Doador".
  String donorNameFor(String donorId) => donorDisplayName(donorId);

  Future<ItemDonation> createItemDonation({
    required String ongId,
    required ItemDonationCategory category,
    required String description,
  }) async {
    final now = _clock();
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

    // The ONG hands this code to the donor when the item is received. The hash
    // is what confirmDelivery checks; the plaintext is kept for the ONG panel.
    final code = _newCode();
    _plainCodes[donation.id] = code;
    _confirmations[donation.id] = DeliveryConfirmation(
      donationId: donation.id,
      codeHash: _hash(code),
      expiresAt: now.add(_codeValidity),
      failedAttempts: 0,
      createdAt: now,
    );
    if (kDebugMode) {
      debugPrint(
        '[mock] Código de confirmação da doação ${donation.id}: $code',
      );
    }

    notifyListeners();
    return donation;
  }

  /// Completes the pending item donation [donationId] if [code] is the one
  /// given by the ONG.
  Future<DeliveryCodeResult> confirmDelivery(
    String donationId,
    String code,
  ) async {
    final confirmation = _confirmations[donationId];
    final donation = _find(donationId);
    if (confirmation == null || donation == null) {
      return DeliveryCodeResult.expired;
    }

    final now = _clock();
    if (!now.isBefore(confirmation.expiresAt)) {
      return DeliveryCodeResult.expired;
    }
    if (confirmation.failedAttempts >= maxFailedAttempts) {
      return DeliveryCodeResult.tooManyAttempts;
    }

    if (_hash(code.trim().toUpperCase()) != confirmation.codeHash) {
      _confirmations[donationId] = DeliveryConfirmation(
        donationId: donationId,
        codeHash: confirmation.codeHash,
        expiresAt: confirmation.expiresAt,
        failedAttempts: confirmation.failedAttempts + 1,
        createdAt: confirmation.createdAt,
      );
      return confirmation.failedAttempts + 1 >= maxFailedAttempts
          ? DeliveryCodeResult.tooManyAttempts
          : DeliveryCodeResult.wrongCode;
    }

    _replace(donation, status: DonationStatus.completed, completedAt: now);
    _confirmations.remove(donationId);
    _plainCodes.remove(donationId);
    notifyListeners();
    return DeliveryCodeResult.confirmed;
  }

  /// Cancels the pending item donation [donationId] on the donor's behalf.
  Future<void> cancelItemDonation(String donationId) async {
    final donation = _find(donationId);
    if (donation == null || donation.status != DonationStatus.pending) return;

    _replace(
      donation,
      status: DonationStatus.canceled,
      canceledAt: _clock(),
      canceledBy: CancelActor.donor,
    );
    _confirmations.remove(donationId);
    _plainCodes.remove(donationId);
    notifyListeners();
  }

  /// How many different ONGs received a delivery from the donor in the month
  /// of [reference].
  int ongsHelpedInMonth(DateTime reference) {
    return {
      for (final donation in _itemDonations)
        if (donation.status == DonationStatus.completed &&
            donation.completedAt != null &&
            donation.completedAt!.year == reference.year &&
            donation.completedAt!.month == reference.month)
          donation.ongId,
    }.length;
  }

  ItemDonation? _find(String id) {
    for (final donation in _itemDonations) {
      if (donation.id == id) return donation;
    }
    return null;
  }

  void _replace(
    ItemDonation donation, {
    required DonationStatus status,
    DateTime? completedAt,
    DateTime? canceledAt,
    CancelActor? canceledBy,
  }) {
    final index = _itemDonations.indexOf(donation);
    _itemDonations[index] = ItemDonation(
      id: donation.id,
      donorId: donation.donorId,
      ongId: donation.ongId,
      createdAt: donation.createdAt,
      status: status,
      category: donation.category,
      description: donation.description,
      completedAt: completedAt,
      canceledAt: canceledAt,
      canceledBy: canceledBy,
      cancelReason: donation.cancelReason,
    );
  }

  // Non-cryptographic (32-bit FNV-1a): good enough for a mock, to be replaced
  // by a salted hash computed on the server.
  static String _hash(String code) {
    var hash = 0x811c9dc5;
    for (final unit in code.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16);
  }

  // No 0/O or 1/I, which are easy to misread when typed from a message.
  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String _randomCode() {
    final random = Random.secure();
    return String.fromCharCodes(
      List.generate(
        4,
        (_) => _codeAlphabet.codeUnitAt(random.nextInt(_codeAlphabet.length)),
      ),
    );
  }
}
