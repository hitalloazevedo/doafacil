import '../models/donation/donation.dart';
import '../models/donation/item_donation.dart';
import 'api_client.dart';

enum DeliveryCodeResult { confirmed, wrongCode, expired, tooManyAttempts }

class ConfirmDeliveryResult {
  final DeliveryCodeResult result;
  final ItemDonation? donation;
  final int ongsHelpedThisMonth;

  const ConfirmDeliveryResult({
    required this.result,
    this.donation,
    this.ongsHelpedThisMonth = 0,
  });

  factory ConfirmDeliveryResult.fromJson(Map<String, dynamic> json) {
    final donationJson = json['donation'] as Map<String, dynamic>?;
    return ConfirmDeliveryResult(
      result: DeliveryCodeResult.values.byName(json['result'] as String),
      donation: donationJson != null
          ? ItemDonation.fromJson(donationJson)
          : null,
      ongsHelpedThisMonth: json['ongsHelpedThisMonth'] as int? ?? 0,
    );
  }
}

class OngDonationStats {
  final int pendingCount;
  final int completedThisMonth;
  final int totalCompleted;

  const OngDonationStats({
    required this.pendingCount,
    required this.completedThisMonth,
    this.totalCompleted = 0,
  });

  factory OngDonationStats.fromJson(Map<String, dynamic> json) {
    return OngDonationStats(
      pendingCount: json['pendingCount'] as int? ?? 0,
      completedThisMonth: json['completedThisMonth'] as int? ?? 0,
      totalCompleted: json['totalCompleted'] as int? ?? 0,
    );
  }
}

class OngDonationsDashboardData {
  final OngDonationStats stats;
  final List<ItemDonation> donations;

  const OngDonationsDashboardData({
    required this.stats,
    required this.donations,
  });

  factory OngDonationsDashboardData.fromJson(Map<String, dynamic> json) {
    final items = json['donations'] as List<dynamic>? ?? const [];
    return OngDonationsDashboardData(
      stats: OngDonationStats.fromJson(
        (json['stats'] as Map<String, dynamic>?) ?? const {},
      ),
      donations: [
        for (final item in items)
          ItemDonation.fromJson(item as Map<String, dynamic>),
      ],
    );
  }
}

/// Data Provider de doações de itens (CRUD completo + confirmação de entrega).
class DonationDataProvider {
  DonationDataProvider({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.shared;

  final ApiClient _api;

  Future<ItemDonation> createItemDonation({
    required String ongId,
    required ItemDonationCategory category,
    required String description,
  }) async {
    final json = await _api.post(
      '/donations',
      authenticated: true,
      body: {
        'ongId': ongId,
        'category': category.name,
        'description': description.trim(),
      },
    ) as Map<String, dynamic>;
    return ItemDonation.fromJson(json);
  }

  Future<List<ItemDonation>> fetchDonorDonations() async {
    final data =
        await _api.get('/donations/me', authenticated: true) as List<dynamic>;
    return [
      for (final item in data)
        ItemDonation.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<ItemDonation> updatePendingDonation(
    String donationId, {
    ItemDonationCategory? category,
    String? description,
  }) async {
    final json = await _api.patch(
      '/donations/$donationId',
      authenticated: true,
      body: {
        if (category != null) 'category': category.name,
        if (description != null) 'description': description.trim(),
      },
    ) as Map<String, dynamic>;
    return ItemDonation.fromJson(json);
  }

  Future<ConfirmDeliveryResult> confirmDelivery(
    String donationId,
    String code,
  ) async {
    final json = await _api.post(
      '/donations/$donationId/confirm',
      authenticated: true,
      body: {'code': code.trim().toUpperCase()},
    ) as Map<String, dynamic>;
    return ConfirmDeliveryResult.fromJson(json);
  }

  Future<ItemDonation> cancelDonation(
    String donationId, {
    String? cancelReason,
  }) async {
    final json = await _api.post(
      '/donations/$donationId/cancel',
      authenticated: true,
      body: {
        if (cancelReason != null && cancelReason.trim().isNotEmpty)
          'cancelReason': cancelReason.trim(),
      },
    ) as Map<String, dynamic>;
    return ItemDonation.fromJson(json);
  }

  Future<OngDonationsDashboardData> fetchOngDonations({
    DonationStatus? status,
  }) async {
    final json = await _api.get(
      '/ongs/me/donations',
      authenticated: true,
      queryParameters: {'status': status?.name},
    ) as Map<String, dynamic>;
    return OngDonationsDashboardData.fromJson(json);
  }
}
