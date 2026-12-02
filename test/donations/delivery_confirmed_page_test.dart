import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/donations/delivery_confirmed_page.dart';

ItemDonation _donation() => ItemDonation(
  id: 'd1',
  donorId: 'donor',
  ongId: 'ong',
  createdAt: DateTime(2023, 10, 20),
  status: DonationStatus.completed,
  category: ItemDonationCategory.food,
  description: 'Ração Premium 15kg',
  completedAt: DateTime(2023, 10, 24),
  canceledAt: null,
  canceledBy: null,
  cancelReason: null,
);

Future<void> _pump(WidgetTester tester, {int ongsHelped = 3}) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: DeliveryConfirmedPage(
        donation: _donation(),
        ongName: 'ONG Esperança Animal',
        ongsHelpedThisMonth: ongsHelped,
      ),
    ),
  );
}

void main() {
  testWidgets('shows the thank-you, summary and impact', (tester) async {
    await _pump(tester);

    expect(find.text('Doação entregue com sucesso!'), findsOneWidget);
    expect(find.textContaining('ONG Esperança Animal'), findsOneWidget);
    expect(find.text('Resumo da Doação'), findsOneWidget);
    expect(find.text('Item'), findsOneWidget);
    expect(find.text('Ração Premium 15kg'), findsOneWidget);
    expect(find.text('Categoria'), findsOneWidget);
    expect(find.text('Alimentos'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    expect(find.text('24 de Outubro, 2023'), findsOneWidget);
    expect(find.text('Atualização de Impacto'), findsOneWidget);
    expect(find.textContaining('ajudou 3 ONGs este mês'), findsOneWidget);
  });

  testWidgets('uses the singular for a single ONG', (tester) async {
    await _pump(tester, ongsHelped: 1);

    expect(find.textContaining('ajudou 1 ONG este mês'), findsOneWidget);
    expect(find.textContaining('1 ONGs'), findsNothing);
  });
}
