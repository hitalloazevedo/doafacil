import '../models/donation/item_donation.dart';
import '../models/shared/address.dart';
import '../models/shared/cause.dart';
import '../models/shared/pix_key_type.dart';
import '../models/user/ong.dart';
import 'api_client.dart';

/// Data Provider de ONGs (listagem pública, perfil da própria ONG e revisão Admin).
class OngDataProvider {
  OngDataProvider({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.shared;

  final ApiClient _api;

  Future<List<Ong>> fetchApprovedOngs({
    String? search,
    Cause? cause,
    bool? featured,
  }) async {
    final data = await _api.get(
      '/ongs',
      queryParameters: {
        'search': search?.trim(),
        'cause': cause?.name,
        if (featured != null) 'featured': featured.toString(),
      },
    ) as List<dynamic>;
    return [
      for (final item in data) Ong.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<Ong> fetchOngById(String id) async {
    final json = await _api.get('/ongs/$id') as Map<String, dynamic>;
    return Ong.fromJson(json);
  }

  Future<Ong> fetchMyOng() async {
    final json =
        await _api.get('/ongs/me', authenticated: true) as Map<String, dynamic>;
    return Ong.fromJson(json);
  }

  Future<Ong> updateMyOng({
    String? email,
    String? description,
    String? coverImageUrl,
    Address? address,
    String? whatsappNumber,
    List<Cause>? causes,
    List<ItemDonationCategory>? acceptedCategories,
    String? pixKey,
    PixKeyType? pixKeyType,
  }) async {
    final json = await _api.patch(
      '/ongs/me',
      authenticated: true,
      body: {
        if (email != null) 'email': email.trim(),
        if (description != null) 'description': description.trim(),
        if (coverImageUrl != null) 'coverImageUrl': coverImageUrl.trim(),
        if (address != null) 'address': address.toJson(),
        if (whatsappNumber != null) 'whatsappNumber': whatsappNumber.trim(),
        if (causes != null) 'causes': [for (final c in causes) c.name],
        if (acceptedCategories != null)
          'acceptedCategories': [for (final c in acceptedCategories) c.name],
        if (pixKey != null) 'pixKey': pixKey.trim(),
        if (pixKeyType != null) 'pixKeyType': pixKeyType.name,
      },
    ) as Map<String, dynamic>;
    return Ong.fromJson(json);
  }

  Future<List<Ong>> fetchAdminOngs({
    RegistrationStatus status = RegistrationStatus.pending,
  }) async {
    final data = await _api.get(
      '/admin/ongs',
      authenticated: true,
      queryParameters: {'status': status.name},
    ) as List<dynamic>;
    return [
      for (final item in data) Ong.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<Ong> updateOngStatus(
    String ongId, {
    required RegistrationStatus status,
    bool? featured,
  }) async {
    final json = await _api.patch(
      '/admin/ongs/$ongId/status',
      authenticated: true,
      body: {'registrationStatus': status.name, 'featured': ?featured},
    ) as Map<String, dynamic>;
    return Ong.fromJson(json);
  }
}
