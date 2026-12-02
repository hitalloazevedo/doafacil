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

  String get fullName => '$firstName $lastName'.trim();

  Donor copyWith({
    String? email,
    String? firstName,
    String? lastName,
    String? whatsappNumber,
    Address? address,
  }) {
    return Donor(
      id: id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      address: address ?? this.address,
    );
  }

  factory Donor.fromJson(Map<String, dynamic> json) {
    return Donor(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      whatsappNumber: json['whatsappNumber'] as String? ?? '',
      address: Address.fromJson(
        (json['address'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'whatsappNumber': whatsappNumber,
      'address': address.toJson(),
    };
  }
}
