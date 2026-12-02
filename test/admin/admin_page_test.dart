import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/admin/admin_ong_detail_page.dart';
import 'package:doafacil/admin/admin_page.dart';
import 'package:doafacil/core/models/user/ong.dart';

import '../support/fake_data_providers.dart';
import '../support/ong_factory.dart';

Future<FakeOngDataProvider> _pump(
  WidgetTester tester, {
  List<Ong>? pending,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final provider = FakeOngDataProvider(
    ongs:
        pending ??
        [
          buildOng(id: 'a', name: 'ONG Alfa'),
          buildOng(id: 'b', name: 'ONG Beta'),
        ],
  );
  await tester.pumpWidget(
    buildTestApp(
      home: const Scaffold(body: AdminPage()),
      ongProvider: provider,
    ),
  );
  await tester.pumpAndSettle();
  return provider;
}

void main() {
  testWidgets('lists every pending ONG with its registration data', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Gestão de Cadastros de ONGs'), findsOneWidget);
    expect(find.text('ONG Alfa'), findsOneWidget);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('CNPJ 12.345.678/0001-90'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('approve-a')), findsOneWidget);
  });

  testWidgets('approving asks for confirmation and removes the ONG', (
    tester,
  ) async {
    final provider = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('approve-a')));
    await tester.pumpAndSettle();
    expect(find.text('Aprovar ONG?'), findsOneWidget);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(provider.approvedIds, ['a']);
    expect(find.text('ONG Alfa'), findsNothing);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('ONG Alfa aprovada'), findsOneWidget);
  });

  testWidgets('shows an empty state when nothing is pending', (tester) async {
    await _pump(tester, pending: []);

    expect(find.text('Nenhuma ONG pendente de aprovação.'), findsOneWidget);
  });

  testWidgets('tapping a card opens the full registration details', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminOngDetailPage), findsOneWidget);
    expect(find.text('Aprovar cadastro'), findsOneWidget);
    expect(find.text('Rejeitar cadastro'), findsOneWidget);
  });

  testWidgets('rejecting from the details returns to the updated list', (
    tester,
  ) async {
    final provider = await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejeitar cadastro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(provider.rejectedIds, ['a']);
    expect(find.byType(AdminOngDetailPage), findsNothing);
    expect(find.text('ONG Alfa'), findsNothing);
  });
}
