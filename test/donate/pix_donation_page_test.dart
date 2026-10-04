import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/donation_repository.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/donate/donate_page.dart';
import 'package:doafacil/donate/pix_donation_page.dart';

final _ong = Ong(
  id: 'ong-1',
  email: 'ong@example.org',
  name: 'ONG Teste',
  taxID: '12.345.678/0001-90',
  address: Address(
    street: 'Rua Teste, 1',
    city: 'Campinas',
    state: 'SP',
    zipCode: '13000-000',
  ),
  causes: const [Cause.hunger],
  acceptedCategories: const [],
  description: 'Descrição',
  coverImageUrl: 'https://example.org/cover.png',
  registrationStatus: RegistrationStatus.approved,
  whatsappNumber: '+5519999990000',
  pixKey: 'chave-pix-da-ong',
  pixKeyType: PixKeyType.random,
  featured: false,
);

Future<void> _pump(
  WidgetTester tester, {
  Ong? ong,
  DonationRepository? repository,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    PixDonationPage(ong: ong, repository: repository),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

VoidCallback? _generateOnPressed(WidgetTester tester) => tester
    .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Gerar PIX'))
    .onPressed;

void main() {
  testWidgets('shows the preset amounts and the custom field', (tester) async {
    await _pump(tester);

    for (final label in ['R\$ 10', 'R\$ 25', 'R\$ 50', 'R\$ 100']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Ou insira outro valor'), findsOneWidget);
    expect(_generateOnPressed(tester), isNull);
  });

  testWidgets('selecting a preset enables "Gerar PIX"', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('R\$ 50'));
    await tester.pump();

    expect(_generateOnPressed(tester), isNotNull);
  });

  testWidgets('a zero or invalid custom amount keeps it disabled', (
    tester,
  ) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField), '0,00');
    await tester.pump();
    expect(_generateOnPressed(tester), isNull);

    await tester.enterText(find.byType(TextField), '12,5');
    await tester.pump();
    expect(_generateOnPressed(tester), isNotNull);
  });

  testWidgets('typing a custom amount clears the selected preset', (
    tester,
  ) async {
    final repository = DonationRepository();
    await _pump(tester, ong: _ong, repository: repository);

    await tester.tap(find.text('R\$ 50'));
    await tester.enterText(find.byType(TextField), '30');
    await tester.pump();
    await tester.tap(find.text('Gerar PIX'));
    await tester.pumpAndSettle();

    expect(repository.monetaryDonations.single.amountInCents, 3000);
  });

  testWidgets('generating a Pix for an ONG saves it and shows its key', (
    tester,
  ) async {
    final repository = DonationRepository();
    await _pump(tester, ong: _ong, repository: repository);

    await tester.tap(find.text('R\$ 25'));
    await tester.pump();
    await tester.tap(find.text('Gerar PIX'));
    await tester.pumpAndSettle();

    final saved = repository.monetaryDonations.single;
    expect(saved.ongId, 'ong-1');
    expect(saved.amountInCents, 2500);
    expect(saved.pixKey, 'chave-pix-da-ong');
    expect(saved.pixKeyType, PixKeyType.random);

    expect(find.text('PIX gerado'), findsOneWidget);
    expect(find.text('R\$ 25,00'), findsOneWidget);
    expect(find.text('chave-pix-da-ong'), findsOneWidget);

    await tester.tap(find.text('Concluir'));
    await tester.pumpAndSettle();
    expect(find.byType(PixDonationPage), findsNothing);
  });

  testWidgets('open donation is saved without ONG or Pix key', (tester) async {
    final repository = DonationRepository();
    await _pump(tester, repository: repository);

    await tester.tap(find.text('R\$ 10'));
    await tester.pump();
    await tester.tap(find.text('Gerar PIX'));
    await tester.pumpAndSettle();

    final saved = repository.monetaryDonations.single;
    expect(saved.ongId, isNull);
    expect(saved.pixKey, isNull);
    expect(find.textContaining('doação em aberto'), findsOneWidget);
  });

  testWidgets('Doar tab "Doação Pix" opens the Pix page', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DonatePage())),
    );

    await tester.tap(find.text('Doação Pix'));
    await tester.pumpAndSettle();

    expect(find.byType(PixDonationPage), findsOneWidget);
  });
}
