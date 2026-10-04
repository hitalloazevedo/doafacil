import 'donation.dart';

enum ItemDonationCategory { food, clothing, hygiene, toys, medicine, other }

enum CancelActor { donor, ong, system }

class ItemDonation extends Donation {
  final String description;
  final ItemDonationCategory category;
  final DonationStatus status;
  final DateTime? completedAt;
  final DateTime? canceledAt;
  final CancelActor? canceledBy;
  final String? cancelReason;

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
  });
}
