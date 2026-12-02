import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/utils/date_format.dart';
import 'package:doafacil/donations/delivery_confirmed_page.dart';
import 'package:doafacil/donations/donations_page.dart';

import '../support/fake_data_providers.dart';
import '../support/ong_factory.dart';

ItemDonation _pendingDonation({
  String id = 'don-1',
  String description = 'Cesta Básica Completa',
  DateTime? createdAt,
}) {
  return ItemDonation(
    id: id,
    donorId: 'donor-1',
    ongId: 'ong-1',
    createdAt: createdAt ?? DateTime.now(),
    status: DonationStatus.pending,
    category: ItemDonationCategory.food,
    description: description,
    completedAt: null,
    canceledAt: null,
    canceledBy: null,
    cancelReason: null,
    confirmationCode: 'A4B2',
  );
}

Future<FakeDonationDataProvider> _pump(
  WidgetTester tester, {
  List<ItemDonation>? seed,
  VoidCallback? onGoHome,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final donationProvider = FakeDonationDataProvider(seed: seed);
  final ongProvider = FakeOngDataProvider(
    ongs: [
      buildOng(
        id: 'ong-1',
        name: 'Lar Esperança',
        status: RegistrationStatus.approved,
      ),
    ],
  );

  await tester.pumpWidget(
    buildTestApp(
      ongProvider: ongProvider,
      donationProvider: donationProvider,
      home: Scaffold(body: DonationsPage(onGoHome: onGoHome)),
    ),
  );
  await tester.pumpAndSettle();
  return donationProvider;
}

void main() {
  testWidgets('shows the title and an empty state', (tester) async {
    await _pump(tester);

    expect(find.text('Minhas Doações'), findsOneWidget);
    expect(
      find.text('Você ainda não fez nenhuma doação de item.'),
      findsOneWidget,
    );
  });

  testWidgets('a pending donation shows details, edit, confirm and cancel', (
    tester,
  ) async {
    await _pump(tester, seed: [_pendingDonation()]);

    expect(find.text('Cesta Básica Completa'), findsOneWidget);
    expect(find.text('Aguardando Coleta'), findsOneWidget);
    expect(find.textContaining('Lar Esperança'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Código de Confirmação da ONG:'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('editing a pending donation updates description via BLoC', (
    tester,
  ) async {
    await _pump(tester, seed: [_pendingDonation()]);

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar doação pendente'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '2 Cestas Básicas Grandes',
    );
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('2 Cestas Básicas Grandes'), findsOneWidget);
  });

  testWidgets('a correct code opens the delivery confirmation page', (
    tester,
  ) async {
    await _pump(tester, seed: [_pendingDonation()]);

    await tester.enterText(find.byType(TextField), 'a4b2');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(find.byType(DeliveryConfirmedPage), findsOneWidget);
    expect(find.text('Doação entregue com sucesso!'), findsOneWidget);
    expect(find.textContaining('Lar Esperança'), findsOneWidget);
    expect(find.text(formatLongDate(DateTime.now())), findsOneWidget);
  });

  testWidgets('a wrong code shows an error and keeps it pending', (
    tester,
  ) async {
    await _pump(tester, seed: [_pendingDonation()]);

    await tester.enterText(find.byType(TextField), 'ZZZZ');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('Código incorreto.'), findsOneWidget);
    expect(find.text('Aguardando Coleta'), findsOneWidget);
  });

  testWidgets('cancelling asks for confirmation first', (tester) async {
    await _pump(tester, seed: [_pendingDonation()]);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelar doação?'), findsOneWidget);

    await tester.tap(find.text('Cancelar doação'));
    await tester.pumpAndSettle();

    expect(find.text('Cancelada'), findsOneWidget);
  });

  testWidgets('the WhatsApp button copies the ONG number', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, seed: [_pendingDonation()]);

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(copied, '+5519999990000');
  });
}
