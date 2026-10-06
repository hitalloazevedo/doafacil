import '../shared/address.dart';
import 'user.dart';

class Donor extends User {
  final String firstName;
  final String lastName;
  final String whatsappNumber;
  final Address address;

  Donor({
    required super.id,
    required super.email,
    required this.firstName,
    required this.lastName,
    required this.whatsappNumber,
    required this.address,
  });
}
