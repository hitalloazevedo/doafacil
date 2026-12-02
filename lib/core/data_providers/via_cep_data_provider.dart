import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/shared/address.dart';

/// Data Provider para consulta ao WebService público de terceiros ViaCEP
/// (`https://viacep.com.br/ws/{cep}/json/`), preenchendo rua, cidade e estado.
class ViaCepDataProvider {
  ViaCepDataProvider({http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<Address?> lookupCep(String rawCep) async {
    final digits = rawCep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return null;

    try {
      final response = await _http
          .get(Uri.parse('https://viacep.com.br/ws/$digits/json/'))
          .timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) return null;

      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (data['erro'] == true) return null;

      return Address(
        street: data['logradouro'] as String? ?? '',
        city: data['localidade'] as String? ?? '',
        state: data['uf'] as String? ?? '',
        zipCode: data['cep'] as String? ?? rawCep,
      );
    } catch (_) {
      return null;
    }
  }
}
