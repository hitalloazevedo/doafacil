import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/donation/item_donation.dart';
import '../models/shared/address.dart';
import '../models/shared/pix_key_type.dart';
import '../models/user/ong.dart';

/// Reads ONGs from the bundled JSON. Admin decisions and profile edits are kept
/// in memory only, so they last until the app restarts.
class OngRepository {
  OngRepository();

  static final shared = OngRepository();

  final _decisions = <String, RegistrationStatus>{};
  final _profileOverrides = <String, Ong>{};

  Future<List<Ong>> _fetchAll() async {
    final raw = await rootBundle.loadString('assets/data/ongs.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data.map((item) {
      final base = Ong.fromJson(item as Map<String, dynamic>);
      final ong = _profileOverrides[base.id] ?? base;
      final decision = _decisions[ong.id];
      return decision == null
          ? ong
          : ong.copyWith(registrationStatus: decision);
    }).toList();
  }

  /// ONGs that can receive donations.
  Future<List<Ong>> fetchOngs() async {
    final ongs = await _fetchAll();
    return ongs
        .where((ong) => ong.registrationStatus == RegistrationStatus.approved)
        .toList();
  }

  Future<Ong?> fetchById(String id) async {
    final ongs = await _fetchAll();
    for (final ong in ongs) {
      if (ong.id == id) return ong;
    }
    return null;
  }

  /// Registrations waiting for an admin's decision.
  Future<List<Ong>> fetchPendingOngs() async {
    final ongs = await _fetchAll();
    return ongs
        .where((ong) => ong.registrationStatus == RegistrationStatus.pending)
        .toList();
  }

  Future<void> approveOng(String id) async {
    _decisions[id] = RegistrationStatus.approved;
  }

  Future<void> rejectOng(String id) async {
    _decisions[id] = RegistrationStatus.rejected;
  }

  /// In-memory profile update for the ONG panel (lost on restart).
  /// Returns false if the ONG id is unknown.
  Future<bool> updateProfile(
    String id, {
    String? email,
    String? description,
    Address? address,
    String? whatsappNumber,
    String? pixKey,
    PixKeyType? pixKeyType,
    List<ItemDonationCategory>? acceptedCategories,
  }) async {
    final current = await fetchById(id);
    if (current == null) return false;
    _profileOverrides[id] = current.copyWith(
      email: email,
      description: description,
      address: address,
      whatsappNumber: whatsappNumber,
      pixKey: pixKey,
      pixKeyType: pixKeyType,
      acceptedCategories: acceptedCategories,
    );
    return true;
  }
}
