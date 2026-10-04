import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/user/ong.dart';

class OngRepository {
  const OngRepository();

  Future<List<Ong>> fetchOngs() async {
    final raw = await rootBundle.loadString('assets/data/ongs.json');
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => Ong.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
