import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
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

Future<void> _pump(WidgetTester tester) async {
  final ong = _ong;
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
              MaterialPageRoute(builder: (_) => PixDonationPage(ong: ong)),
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

  testWidgets('typing a custom amount replaces the selected preset', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.text('R\$ 50'));
    await tester.enterText(find.byType(TextField), '30');
    await tester.pump();
    await tester.tap(find.text('Gerar PIX'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 30,00'), findsOneWidget);
  });

  testWidgets('generating a Pix shows the amount and the ONG key', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.text('R\$ 25'));
    await tester.pump();
    await tester.tap(find.text('Gerar PIX'));
    await tester.pumpAndSettle();

    expect(find.text('PIX gerado'), findsOneWidget);
    expect(find.text('R\$ 25,00'), findsOneWidget);
    expect(find.text('chave-pix-da-ong'), findsOneWidget);
    expect(
      find.textContaining('Muito obrigado pelo seu apoio'),
      findsOneWidget,
    );
    expect(find.textContaining('não intermedia'), findsOneWidget);

    await tester.tap(find.text('Concluir'));
    await tester.pumpAndSettle();
    expect(find.byType(PixDonationPage), findsNothing);
  });
}
