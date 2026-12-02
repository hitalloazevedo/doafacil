import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/received/received_page.dart';
import 'package:doafacil/received/widgets/received_donation_card.dart';

import '../support/fake_data_providers.dart';

List<ItemDonation> _sampleOngDonations() {
  final now = DateTime(2026, 10, 15, 12);
  return [
    ItemDonation(
      id: 'd1',
      donorId: 'donor-maria',
      ongId: 'prato-cheio',
      createdAt: now.subtract(const Duration(hours: 2)),
      status: DonationStatus.pending,
      category: ItemDonationCategory.clothing,
      description: 'Roupas de Inverno',
      completedAt: null,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
      donorName: 'Maria Silva',
      confirmationCode: 'M8K2',
    ),
    ItemDonation(
      id: 'd2',
      donorId: 'donor-joao',
      ongId: 'prato-cheio',
      createdAt: now.subtract(const Duration(days: 1)),
      status: DonationStatus.pending,
      category: ItemDonationCategory.food,
      description: 'Alimentos Não Perecíveis',
      completedAt: null,
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
      donorName: 'João Souza',
      confirmationCode: 'J2X9',
    ),
    ItemDonation(
      id: 'd3',
      donorId: 'donor-ana',
      ongId: 'prato-cheio',
      createdAt: now.subtract(const Duration(days: 5)),
      status: DonationStatus.completed,
      category: ItemDonationCategory.food,
      description: 'Cesta básica',
      completedAt: now.subtract(const Duration(days: 4)),
      canceledAt: null,
      canceledBy: null,
      cancelReason: null,
      donorName: 'Ana Costa',
    ),
  ];
}

void main() {
  Future<void> pumpPage(WidgetTester tester, {List<ItemDonation>? seed}) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: ReceivedPage()),
        donationProvider: FakeDonationDataProvider(
          seed: seed ?? _sampleOngDonations(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows real item stats and pending confirmation codes', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Painel de Doações'), findsOneWidget);
    expect(find.text('Total de Doações Concluídas'), findsOneWidget);
    expect(find.text('Maria Silva'), findsOneWidget);
    expect(find.text('M8-K2'), findsOneWidget);
    expect(find.text('João Souza'), findsOneWidget);
    expect(find.text('J2-X9'), findsOneWidget);
  });

  testWidgets('switching to Recebidos lists completed donations', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Recebidos'));
    await tester.pumpAndSettle();

    expect(find.text('Doações recebidas'), findsOneWidget);
    expect(find.text('Ana Costa'), findsOneWidget);
    expect(find.text('M8-K2'), findsNothing);
  });

  testWidgets('empty filter shows a friendly message', (tester) async {
    await pumpPage(tester, seed: const []);

    expect(find.text('Nenhuma doação neste filtro.'), findsOneWidget);
  });

  testWidgets('ReceivedDonationCard survives an empty donor name', (
    tester,
  ) async {
    final donation = _sampleOngDonations().first;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReceivedDonationCard(
            donation: donation,
            donorName: '',
            confirmationCode: 'ABCD',
          ),
        ),
      ),
    );

    expect(find.text('?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
