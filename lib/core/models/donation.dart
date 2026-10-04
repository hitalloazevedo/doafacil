import 'ong.dart';
import 'person.dart';

enum DonationType { items, money }

enum DonationStatus { awaitingCollection, completed, cancelled }

class Donation {
  const Donation({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.launchDate,
    required this.recipientOng,
    required this.senderUser,
    this.scheduledLabel,
    this.deliveredAt,
  });

  final String id;
  final String title;
  final DonationType type;
  final DonationStatus status;
  final DateTime launchDate;
  final Ong recipientOng;
  final Person senderUser;
  final String? scheduledLabel;
  final DateTime? deliveredAt;
}
