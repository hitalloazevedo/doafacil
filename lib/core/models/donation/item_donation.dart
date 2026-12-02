import 'donation.dart';

enum ItemDonationCategory { food, clothing, hygiene, toys, medicine, other }

enum CancelActor { donor, ong, system }

class OngSummary {
  final String id;
  final String name;
  final String whatsappNumber;
  final String coverImageUrl;

  const OngSummary({
    required this.id,
    required this.name,
    required this.whatsappNumber,
    required this.coverImageUrl,
  });

  factory OngSummary.fromJson(Map<String, dynamic> json) {
    return OngSummary(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      whatsappNumber: json['whatsappNumber'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'whatsappNumber': whatsappNumber,
      'coverImageUrl': coverImageUrl,
    };
  }
}

class ItemDonation extends Donation {
  final String description;
  final ItemDonationCategory category;
  final DonationStatus status;
  final DateTime? completedAt;
  final DateTime? canceledAt;
  final CancelActor? canceledBy;
  final String? cancelReason;
  final OngSummary? ongSummary;
  final String? donorName;
  final String? donorWhatsapp;
  final String? confirmationCode;

  ItemDonation({
    required super.id,
    required super.donorId,
    required super.ongId,
    required this.status,
    required this.canceledAt,
    required this.canceledBy,
    required this.cancelReason,
    required this.description,
    required this.category,
    required super.createdAt,
    required this.completedAt,
    this.ongSummary,
    this.donorName,
    this.donorWhatsapp,
    this.confirmationCode,
  });

  ItemDonation copyWith({
    String? description,
    ItemDonationCategory? category,
    DonationStatus? status,
    DateTime? completedAt,
    DateTime? canceledAt,
    CancelActor? canceledBy,
    String? cancelReason,
    OngSummary? ongSummary,
    String? donorName,
    String? donorWhatsapp,
    String? confirmationCode,
    bool clearConfirmationCode = false,
  }) {
    return ItemDonation(
      id: id,
      donorId: donorId,
      ongId: ongId,
      createdAt: createdAt,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      canceledAt: canceledAt ?? this.canceledAt,
      canceledBy: canceledBy ?? this.canceledBy,
      cancelReason: cancelReason ?? this.cancelReason,
      ongSummary: ongSummary ?? this.ongSummary,
      donorName: donorName ?? this.donorName,
      donorWhatsapp: donorWhatsapp ?? this.donorWhatsapp,
      confirmationCode: clearConfirmationCode
          ? null
          : (confirmationCode ?? this.confirmationCode),
    );
  }

  factory ItemDonation.fromJson(Map<String, dynamic> json) {
    final canceledByRaw = json['canceledBy'] as String?;
    final ongRaw = json['ong'] as Map<String, dynamic>?;
    return ItemDonation(
      id: json['id'] as String,
      donorId: json['donorId'] as String,
      ongId: json['ongId'] as String,
      category: ItemDonationCategory.values.byName(
        json['category'] as String? ?? 'other',
      ),
      description: json['description'] as String? ?? '',
      status: DonationStatus.values.byName(
        json['status'] as String? ?? 'pending',
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      canceledAt: json['canceledAt'] != null
          ? DateTime.parse(json['canceledAt'] as String)
          : null,
      canceledBy: canceledByRaw != null
          ? CancelActor.values.byName(canceledByRaw)
          : null,
      cancelReason: json['cancelReason'] as String?,
      ongSummary: ongRaw != null ? OngSummary.fromJson(ongRaw) : null,
      donorName: json['donorName'] as String?,
      donorWhatsapp: json['donorWhatsapp'] as String?,
      confirmationCode: json['confirmationCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donorId': donorId,
      'ongId': ongId,
      'category': category.name,
      'description': description,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'canceledAt': canceledAt?.toIso8601String(),
      'canceledBy': canceledBy?.name,
      'cancelReason': cancelReason,
      if (ongSummary != null) 'ong': ongSummary!.toJson(),
      if (donorName != null) 'donorName': donorName,
      if (donorWhatsapp != null) 'donorWhatsapp': donorWhatsapp,
      if (confirmationCode != null) 'confirmationCode': confirmationCode,
    };
  }
}
