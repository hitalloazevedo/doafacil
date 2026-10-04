import '../shared/pix_key_type.dart';
import 'donation.dart';

class MonetaryDonation extends Donation {
  final int amountInCents;
  final String pixKey;
  final PixKeyType pixKeyType;

  MonetaryDonation({
    required super.id,
    required super.donorId,
    required super.ongId,
    required this.amountInCents,
    required this.pixKey,
    required this.pixKeyType,
    required super.createdAt,
  });
}
