import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/donation_repository.dart';
import 'package:doafacil/core/data/mock_donations.dart';
import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/utils/date_format.dart';
import 'package:doafacil/donations/delivery_confirmed_page.dart';
import 'package:doafacil/donations/donations_page.dart';

import '../support/ong_factory.dart';

class _FakeOngRepository extends OngRepository {
  @override
  Future<List<Ong>> fetchOngs() async => [
    buildOng(
      id: 'ong-1',
      name: 'Lar Esperança',
      status: RegistrationStatus.approved,
    ),
  ];
}

/// Resolves every ONG id used by the mock donations.
class _MockOngRepository extends OngRepository {
  static const _names = {
    'prato-cheio': 'Prato Cheio',
    'mesa-solidaria': 'Mesa Solidária',
    'amigos-de-patas': 'Amigos de Patas',
    'agasalho-acolhedor': 'Agasalho Acolhedor',
    'espaco-crianca-feliz': 'Espaço Criança Feliz',
  };

  @override
  Future<List<Ong>> fetchOngs() async => [
    for (final entry in _names.entries)
      buildOng(
        id: entry.key,
        name: entry.value,
        status: RegistrationStatus.approved,
      ),
  ];
}

late DonationRepository _repository;

Future<ItemDonation> _addDonation(
  WidgetTester tester, {
  String description = 'Cesta Básica Completa',
}) async {
  return (await tester.runAsync(
    () => _repository.createItemDonation(
      ongId: 'ong-1',
      category: ItemDonationCategory.food,
      description: description,
    ),
  ))!;
}

Future<void> _pump(WidgetTester tester, {VoidCallback? onGoHome}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  _repository = DonationRepository(newCode: () => 'A4B2');
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: DonationsPage(
          donationRepository: _repository,
          ongRepository: _FakeOngRepository(),
          onGoHome: onGoHome,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the title and an empty state, with no money tab', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Minhas Doações'), findsOneWidget);
    expect(find.text('Dinheiro'), findsNothing);
    expect(find.byType(TabBar), findsNothing);
    expect(
      find.text('Você ainda não fez nenhuma doação de item.'),
      findsOneWidget,
    );
  });

  testWidgets('a pending donation shows its details and actions', (
    tester,
  ) async {
    await _pump(tester);
    await _addDonation(tester);
    await tester.pumpAndSettle();

    expect(find.text('Cesta Básica Completa'), findsOneWidget);
    expect(find.text('Aguardando Coleta'), findsOneWidget);
    expect(find.text('Para: Lar Esperança'), findsOneWidget);
    expect(find.textContaining('Solicitada em'), findsOneWidget);
    expect(find.text('Código de Confirmação da ONG:'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('"Confirmar" stays disabled until a code is typed', (
    tester,
  ) async {
    await _pump(tester);
    await _addDonation(tester);
    await tester.pumpAndSettle();

    ElevatedButton button() => tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Confirmar'),
    );
    expect(button().onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'A4B2');
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });

  testWidgets('a correct code opens the delivery confirmation page', (
    tester,
  ) async {
    await _pump(tester);
    final donation = await _addDonation(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a4b2');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(find.byType(DeliveryConfirmedPage), findsOneWidget);
    expect(find.text('Doação entregue com sucesso!'), findsOneWidget);
    expect(find.textContaining('Lar Esperança'), findsOneWidget);
    expect(find.text('Resumo da Doação'), findsOneWidget);
    expect(find.text('Cesta Básica Completa'), findsOneWidget);
    expect(find.text('Alimentos'), findsOneWidget);
    expect(find.text(formatLongDate(DateTime.now())), findsOneWidget);
    expect(find.text('Atualização de Impacto'), findsOneWidget);
    expect(find.textContaining('ajudou 1 ONG este mês'), findsOneWidget);
    expect(_repository.itemDonations.single.id, donation.id);
  });

  testWidgets('leaving the confirmation shows the donation as delivered', (
    tester,
  ) async {
    var wentHome = false;
    await _pump(tester, onGoHome: () => wentHome = true);
    await _addDonation(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'A4B2');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(wentHome, isFalse);
    expect(find.byType(DeliveryConfirmedPage), findsNothing);
    expect(find.text('Concluída'), findsOneWidget);
    expect(find.textContaining('Entregue em'), findsOneWidget);
    expect(find.text('Código de Confirmação da ONG:'), findsNothing);
  });

  testWidgets('"Voltar para o Início" closes the page and goes home', (
    tester,
  ) async {
    var wentHome = false;
    await _pump(tester, onGoHome: () => wentHome = true);
    await _addDonation(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'A4B2');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Voltar para o Início'));
    await tester.pumpAndSettle();

    expect(wentHome, isTrue);
    expect(find.byType(DeliveryConfirmedPage), findsNothing);
  });

  testWidgets('a wrong code shows an error and keeps it pending', (
    tester,
  ) async {
    await _pump(tester);
    await _addDonation(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ZZZZ');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('Código incorreto.'), findsOneWidget);
    expect(find.text('Aguardando Coleta'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ZZZY');
    await tester.pump();
    expect(find.text('Código incorreto.'), findsNothing);
  });

  testWidgets('cancelling asks for confirmation first', (tester) async {
    await _pump(tester);
    await _addDonation(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelar doação?'), findsOneWidget);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Aguardando Coleta'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar doação'));
    await tester.pumpAndSettle();

    expect(find.text('Cancelada'), findsOneWidget);
    expect(find.textContaining('Cancelada em'), findsOneWidget);
    expect(find.text('Aguardando Coleta'), findsNothing);
  });

  testWidgets('lists the newest donation first', (tester) async {
    await _pump(tester);
    await _addDonation(tester, description: 'Primeira');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await _addDonation(tester, description: 'Segunda');
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Segunda')).dy,
      lessThan(tester.getTopLeft(find.text('Primeira')).dy),
    );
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
    await _pump(tester);
    await _addDonation(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();

    expect(copied, '+5519999990000');
    expect(
      find.text('WhatsApp da ONG copiado: +5519999990000'),
      findsOneWidget,
    );
  });

  testWidgets('the mock history shows pending, delivered and canceled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DonationsPage(
            donationRepository: DonationRepository(
              seed: buildMockItemDonations(DateTime.now()),
            ),
            ongRepository: _MockOngRepository(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aguardando Coleta'), findsNWidgets(3));
    expect(find.text('Concluída'), findsNWidgets(2));
    expect(find.text('Cancelada'), findsOneWidget);
    expect(find.text('Cesta Básica Completa'), findsOneWidget);
    expect(find.text('Para: Prato Cheio'), findsOneWidget);
    expect(find.text('Roupas de Inverno'), findsOneWidget);
    // Only the pending ones can be confirmed or cancelled.
    expect(find.text('Código de Confirmação da ONG:'), findsNWidgets(3));
  });
}
