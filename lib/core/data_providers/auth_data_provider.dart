import '../models/donation/item_donation.dart';
import '../models/shared/address.dart';
import '../models/shared/cause.dart';
import '../models/shared/pix_key_type.dart';
import '../models/user/admin.dart';
import '../models/user/donor.dart';
import '../models/user/ong.dart';
import '../models/user/user.dart';
import 'api_client.dart';

class AuthSessionData {
  final UserType userType;
  final Donor? donor;
  final Ong? ong;
  final Admin? admin;
  final String? token;

  const AuthSessionData({
    required this.userType,
    this.donor,
    this.ong,
    this.admin,
    this.token,
  });

  User get user => switch (userType) {
    UserType.donor => donor!,
    UserType.ong => ong!,
    UserType.admin => admin!,
  };

  String get displayName => switch (userType) {
    UserType.donor => donor?.fullName ?? 'Doador',
    UserType.ong => ong?.name ?? 'ONG',
    UserType.admin => admin?.name ?? 'Administrador',
  };

  AuthSessionData copyWith({Donor? donor, Ong? ong, Admin? admin}) {
    return AuthSessionData(
      userType: userType,
      donor: donor ?? this.donor,
      ong: ong ?? this.ong,
      admin: admin ?? this.admin,
      token: token,
    );
  }

  factory AuthSessionData.fromJson(Map<String, dynamic> json) {
    final userType = UserType.values.byName(json['userType'] as String);
    final donorJson = json['donor'] as Map<String, dynamic>?;
    final ongJson = json['ong'] as Map<String, dynamic>?;
    final adminJson = json['admin'] as Map<String, dynamic>?;
    return AuthSessionData(
      userType: userType,
      donor: donorJson != null ? Donor.fromJson(donorJson) : null,
      ong: ongJson != null ? Ong.fromJson(ongJson) : null,
      admin: adminJson != null ? Admin.fromJson(adminJson) : null,
      token: json['token'] as String?,
    );
  }
}

/// Data Provider de autenticação e perfil do usuário autenticado.
class AuthDataProvider {
  AuthDataProvider({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.shared;

  final ApiClient _api;

  Future<bool> hasStoredToken() async {
    final token = await _api.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<AuthSessionData> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.post(
      '/auth/login',
      body: {'email': email.trim(), 'password': password},
    ) as Map<String, dynamic>;
    final session = AuthSessionData.fromJson(json);
    if (session.token != null) {
      await _api.saveToken(session.token!);
    }
    return session;
  }

  Future<AuthSessionData> registerDonor({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String whatsappNumber,
    required Address address,
  }) async {
    final json = await _api.post(
      '/auth/register/donor',
      body: {
        'email': email.trim(),
        'password': password,
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'whatsappNumber': whatsappNumber.trim(),
        'address': address.toJson(),
      },
    ) as Map<String, dynamic>;
    final session = AuthSessionData.fromJson(json);
    if (session.token != null) {
      await _api.saveToken(session.token!);
    }
    return session;
  }

  Future<AuthSessionData> registerOng({
    required String email,
    required String password,
    required String name,
    required String taxID,
    required Address address,
    required String whatsappNumber,
    required String description,
    required String coverImageUrl,
    required List<Cause> causes,
    required List<ItemDonationCategory> acceptedCategories,
    required String pixKey,
    required PixKeyType pixKeyType,
  }) async {
    final json = await _api.post(
      '/auth/register/ong',
      body: {
        'email': email.trim(),
        'password': password,
        'name': name.trim(),
        'taxID': taxID.trim(),
        'address': address.toJson(),
        'whatsappNumber': whatsappNumber.trim(),
        'description': description.trim(),
        'coverImageUrl': coverImageUrl.trim(),
        'causes': [for (final c in causes) c.name],
        'acceptedCategories': [for (final c in acceptedCategories) c.name],
        'pixKey': pixKey.trim(),
        'pixKeyType': pixKeyType.name,
      },
    ) as Map<String, dynamic>;
    final session = AuthSessionData.fromJson(json);
    if (session.token != null) {
      await _api.saveToken(session.token!);
    }
    return session;
  }

  Future<AuthSessionData> fetchCurrentUser() async {
    final json =
        await _api.get('/auth/me', authenticated: true) as Map<String, dynamic>;
    return AuthSessionData.fromJson(json);
  }

  Future<Donor> updateDonorProfile({
    String? email,
    String? firstName,
    String? lastName,
    String? whatsappNumber,
    Address? address,
  }) async {
    final json = await _api.patch(
      '/donors/me',
      authenticated: true,
      body: {
        if (email != null) 'email': email.trim(),
        if (firstName != null) 'firstName': firstName.trim(),
        if (lastName != null) 'lastName': lastName.trim(),
        if (whatsappNumber != null) 'whatsappNumber': whatsappNumber.trim(),
        if (address != null) 'address': address.toJson(),
      },
    ) as Map<String, dynamic>;
    return Donor.fromJson(json);
  }

  Future<void> logout() => _api.clearToken();
}
