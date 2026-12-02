import '../donation/item_donation.dart';
import '../shared/address.dart';
import '../shared/cause.dart';
import '../shared/pix_key_type.dart';
import 'user.dart';

enum RegistrationStatus { pending, approved, rejected }

class Ong extends User {
  final String name;
  final String taxID;
  final Address address;
  final String whatsappNumber;
  final String description;
  final String coverImageUrl;
  final List<Cause> causes;
  final List<ItemDonationCategory> acceptedCategories;
  final String pixKey;
  final PixKeyType pixKeyType;
  final RegistrationStatus registrationStatus;
  final bool featured;
  final int monthlyCompletedDonations;

  Ong({
    required super.id,
    required super.email,
    required this.name,
    required this.taxID,
    required this.address,
    required this.causes,
    required this.acceptedCategories,
    required this.description,
    required this.coverImageUrl,
    required this.registrationStatus,
    required this.whatsappNumber,
    required this.pixKey,
    required this.pixKeyType,
    required this.featured,
    this.monthlyCompletedDonations = 0,
  });

  Ong copyWith({
    String? email,
    Address? address,
    List<Cause>? causes,
    List<ItemDonationCategory>? acceptedCategories,
    String? description,
    String? coverImageUrl,
    RegistrationStatus? registrationStatus,
    String? whatsappNumber,
    String? pixKey,
    PixKeyType? pixKeyType,
    bool? featured,
    int? monthlyCompletedDonations,
  }) {
    return Ong(
      id: id,
      email: email ?? this.email,
      name: name,
      taxID: taxID,
      address: address ?? this.address,
      causes: causes ?? this.causes,
      acceptedCategories: acceptedCategories ?? this.acceptedCategories,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      pixKey: pixKey ?? this.pixKey,
      pixKeyType: pixKeyType ?? this.pixKeyType,
      featured: featured ?? this.featured,
      monthlyCompletedDonations:
          monthlyCompletedDonations ?? this.monthlyCompletedDonations,
    );
  }

  factory Ong.fromJson(Map<String, dynamic> json) {
    return Ong(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      taxID: json['taxID'] as String,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      causes: [
        for (final cause in (json['causes'] as List<dynamic>? ?? const []))
          Cause.values.byName(cause as String),
      ],
      acceptedCategories: [
        for (final category
            in (json['acceptedCategories'] as List<dynamic>? ?? const []))
          ItemDonationCategory.values.byName(category as String),
      ],
      description: json['description'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String? ?? '',
      registrationStatus: RegistrationStatus.values.byName(
        json['registrationStatus'] as String? ?? 'pending',
      ),
      whatsappNumber: json['whatsappNumber'] as String? ?? '',
      pixKey: json['pixKey'] as String? ?? '',
      pixKeyType: PixKeyType.values.byName(
        json['pixKeyType'] as String? ?? 'random',
      ),
      featured: json['featured'] as bool? ?? false,
      monthlyCompletedDonations: json['monthlyCompletedDonations'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'taxID': taxID,
      'address': address.toJson(),
      'causes': [for (final cause in causes) cause.name],
      'acceptedCategories': [
        for (final category in acceptedCategories) category.name,
      ],
      'description': description,
      'coverImageUrl': coverImageUrl,
      'registrationStatus': registrationStatus.name,
      'whatsappNumber': whatsappNumber,
      'pixKey': pixKey,
      'pixKeyType': pixKeyType.name,
      'featured': featured,
      'monthlyCompletedDonations': monthlyCompletedDonations,
    };
  }
}
