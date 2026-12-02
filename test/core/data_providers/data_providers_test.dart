import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doafacil/core/data_providers/api_client.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/data_providers/donation_data_provider.dart';
import 'package:doafacil/core/data_providers/ong_data_provider.dart';
import 'package:doafacil/core/data_providers/via_cep_data_provider.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/user/user.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'AuthDataProvider saves JWT token on login and attaches Bearer header',
    () async {
      String? receivedAuthHeader;

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/auth/login')) {
          return http.Response(
            jsonEncode({
              'token': 'jwt-123',
              'userType': 'donor',
              'donor': {
                'id': 'donor-1',
                'email': 'maria@email.com',
                'firstName': 'Maria',
                'lastName': 'Silva',
                'whatsappNumber': '+5519999991111',
                'address': {
                  'street': 'Rua A, 10',
                  'city': 'Campinas',
                  'state': 'SP',
                  'zipCode': '13010-000',
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/auth/me')) {
          receivedAuthHeader = request.headers['Authorization'];
          return http.Response(
            jsonEncode({
              'userType': 'donor',
              'donor': {
                'id': 'donor-1',
                'email': 'maria@email.com',
                'firstName': 'Maria',
                'lastName': 'Silva',
                'whatsappNumber': '+5519999991111',
                'address': {
                  'street': 'Rua A, 10',
                  'city': 'Campinas',
                  'state': 'SP',
                  'zipCode': '13010-000',
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final client = ApiClient(
        httpClient: mockHttp,
        baseUrl: 'http://localhost:3000/api/v1',
      );
      final auth = AuthDataProvider(apiClient: client);

      final session = await auth.login(
        email: 'maria@email.com',
        password: 'secret',
      );
      expect(session.userType, UserType.donor);
      expect(session.donor?.fullName, 'Maria Silva');

      await auth.fetchCurrentUser();
      expect(receivedAuthHeader, 'Bearer jwt-123');
    },
  );

  test('OngDataProvider parses approved ONGs list from OpenAPI JSON', () async {
    final mockHttp = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': 'prato-cheio',
            'email': 'contato@prato-cheio.org',
            'name': 'Prato Cheio',
            'taxID': '12.345.678/0001-92',
            'address': {
              'street': 'Av. Brasil, 450',
              'city': 'Campinas',
              'state': 'SP',
              'zipCode': '13010-000',
            },
            'whatsappNumber': '+5519999990002',
            'description': 'Refeições solidárias',
            'coverImageUrl': 'https://example.org/prato.jpg',
            'causes': ['hunger'],
            'acceptedCategories': ['food'],
            'pixKey': '12.345.678/0001-92',
            'pixKeyType': 'cnpj',
            'registrationStatus': 'approved',
            'featured': true,
            'monthlyCompletedDonations': 24,
          },
        ]),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final provider = OngDataProvider(
      apiClient: ApiClient(
        httpClient: mockHttp,
        baseUrl: 'http://localhost:3000/api/v1',
      ),
    );
    final ongs = await provider.fetchApprovedOngs();
    expect(ongs, hasLength(1));
    expect(ongs.single.name, 'Prato Cheio');
    expect(ongs.single.monthlyCompletedDonations, 24);
  });

  test('DonationDataProvider parses confirmDelivery response', () async {
    final mockHttp = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'result': 'confirmed',
          'ongsHelpedThisMonth': 2,
          'donation': {
            'id': 'don-1',
            'donorId': 'donor-1',
            'ongId': 'prato-cheio',
            'category': 'food',
            'description': 'Arroz 5kg',
            'status': 'completed',
            'createdAt': '2026-12-01T12:00:00.000Z',
            'completedAt': '2026-12-02T12:00:00.000Z',
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final client = ApiClient(
      httpClient: mockHttp,
      baseUrl: 'http://localhost:3000/api/v1',
    );
    await client.saveToken('jwt-123');
    final provider = DonationDataProvider(apiClient: client);

    final result = await provider.confirmDelivery('don-1', 'a4b2');
    expect(result.result, DeliveryCodeResult.confirmed);
    expect(result.ongsHelpedThisMonth, 2);
    expect(result.donation?.category, ItemDonationCategory.food);
  });

  test('ViaCepDataProvider parses ViaCEP JSON payload', () async {
    final mockHttp = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'cep': '13083-852',
          'logradouro': 'Av. Albert Einstein',
          'localidade': 'Campinas',
          'uf': 'SP',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final viaCep = ViaCepDataProvider(httpClient: mockHttp);
    final address = await viaCep.lookupCep('13083-852');
    expect(address, isNotNull);
    expect(address!.city, 'Campinas');
    expect(address.state, 'SP');
    expect(address.street, 'Av. Albert Einstein');
  });
}
