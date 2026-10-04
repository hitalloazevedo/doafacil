enum DonationType { monetary, item }

enum DonationStatus { pending, completed, canceled }

class Donation {
  final String id;
  final String donorId;

  final String ongId;
  final DateTime createdAt;

  Donation({
    required this.id,
    required this.donorId,
    required this.ongId,
    required this.createdAt,
  });
}
