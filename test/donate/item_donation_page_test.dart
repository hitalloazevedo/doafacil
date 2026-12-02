import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/donate/item_donation_page.dart';
import 'package:doafacil/donate/item_donation_registered_page.dart';

import '../support/fake_data_providers.dart';

Ong _ong(List<ItemDonationCategory> accepted) => Ong(
  id: 'ong-1',
  email: 'ong@example.org',
  name: 'ONG Teste',
  taxID: '12.345.678/0001-90',
  address: const Address(
    street: 'Rua Teste, 1',
    city: 'Campinas',
    state: 'SP',
    zipCode: '13000-000',
  ),
  causes: const [Cause.hunger],
  acceptedCategories: accepted,
  description: 'Descrição',
  coverImageUrl: 'https://example.org/cover.png',
  registrationStatus: RegistrationStatus.approved,
  whatsappNumber: '+5519999990000',
  pixKey: 'ong-1',
  pixKeyType: PixKeyType.random,
  featured: false,
);

Future<FakeDonationDataProvider> _pump(
  WidgetTester tester, {
  required Ong ong,
  FakeDonationDataProvider? provider,
  ValueChanged<int?>? onResult,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final resolved = provider ?? FakeDonationDataProvider();

  await tester.pumpWidget(
    buildTestApp(
      donationProvider: resolved,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              final result = await Navigator.of(context).push<int>(
                MaterialPageRoute(builder: (_) => ItemDonationPage(ong: ong)),
              );
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return resolved;
}

ElevatedButton _confirmButton(WidgetTester tester) =>
    tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Confirmar Doação'),
    );

void main() {
  testWidgets('only offers categories accepted by the ONG', (tester) async {
    await _pump(
      tester,
      ong: _ong([ItemDonationCategory.food, ItemDonationCategory.clothing]),
    );

    expect(find.text('Alimentos'), findsOneWidget);
    expect(find.text('Roupas'), findsOneWidget);
    expect(find.text('Higiene'), findsNothing);
    expect(find.text('Brinquedos'), findsNothing);
    expect(find.text('Outros'), findsNothing);
  });

  testWidgets('confirm is disabled until category and description are set', (
    tester,
  ) async {
    await _pump(
      tester,
      ong: _ong([ItemDonationCategory.food, ItemDonationCategory.clothing]),
    );
    expect(_confirmButton(tester).onPressed, isNull);

    await tester.tap(find.text('Alimentos'));
    await tester.pump();
    expect(_confirmButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(_confirmButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '3 pacotes de arroz');
    await tester.pump();
    expect(_confirmButton(tester).onPressed, isNotNull);
  });

  Future<void> fillAndConfirm(WidgetTester tester) async {
    await tester.tap(find.text('Roupas'));
    await tester.enterText(find.byType(TextField), ' 5 casacos ');
    await tester.pump();
    await tester.tap(find.text('Confirmar Doação'));
    await tester.pumpAndSettle();
  }

  final clothingOng = _ong([
    ItemDonationCategory.food,
    ItemDonationCategory.clothing,
  ]);

  testWidgets('confirming saves the donation via BLoC and shows confirmation', (
    tester,
  ) async {
    final provider = await _pump(tester, ong: clothingOng);

    await fillAndConfirm(tester);

    final saved = provider.donations.single;
    expect(saved.ongId, 'ong-1');
    expect(saved.category, ItemDonationCategory.clothing);
    expect(saved.description, '5 casacos');
    expect(saved.status, DonationStatus.pending);

    expect(find.byType(ItemDonationRegisteredPage), findsOneWidget);
    expect(find.text('Sua intenção de doação foi registrada!'), findsOneWidget);
    expect(find.text('ONG Teste'), findsOneWidget);
    expect(find.text('5 casacos'), findsOneWidget);
  });

  testWidgets('"Ir para Minhas Doações" closes the form with the tab', (
    tester,
  ) async {
    int? result = -1;
    await _pump(tester, ong: clothingOng, onResult: (value) => result = value);
    await fillAndConfirm(tester);

    await tester.tap(find.text('Ir para Minhas Doações'));
    await tester.pumpAndSettle();

    expect(result, registeredGoDonationsTab);
    expect(find.byType(ItemDonationPage), findsNothing);
  });
}
