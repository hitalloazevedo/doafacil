import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/user/ong.dart';

/// Reads ONGs from the bundled JSON. Admin decisions are kept in memory only,
/// so they last until the app restarts.
class OngRepository {
  OngRepository();

  static final shared = OngRepository();

  final _decisions = <String, RegistrationStatus>{};

  Future<List<Ong>> _fetchAll() async {
    final raw = await rootBundle.loadString('assets/data/ongs.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data.map((item) {
      final ong = Ong.fromJson(item as Map<String, dynamic>);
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
}
