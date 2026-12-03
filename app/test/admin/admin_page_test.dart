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

  testWidgets('approved tab lists ONGs without approve/reject buttons', (
    tester,
  ) async {
    await _pump(
      tester,
      pending: [
        buildOng(
          id: 'c',
          name: 'ONG Aprovada',
          status: RegistrationStatus.approved,
        ),
      ],
    );

    // Default filter is "pending", so the approved ONG is hidden at first.
    expect(find.text('ONG Aprovada'), findsNothing);

    await tester.tap(find.text('Aprovada'));
    await tester.pumpAndSettle();

    // The card is listed, but the decision buttons must not be rendered.
    expect(find.text('ONG Aprovada'), findsOneWidget);
    expect(find.byKey(const ValueKey('approve-c')), findsNothing);
    expect(find.byKey(const ValueKey('reject-c')), findsNothing);
  });

  testWidgets('rejected tab lists ONGs without approve/reject buttons', (
    tester,
  ) async {
    await _pump(
      tester,
      pending: [
        buildOng(
          id: 'd',
          name: 'ONG Rejeitada',
          status: RegistrationStatus.rejected,
        ),
      ],
    );

    await tester.tap(find.text('Rejeitada'));
    await tester.pumpAndSettle();

    expect(find.text('ONG Rejeitada'), findsOneWidget);
    expect(find.byKey(const ValueKey('approve-d')), findsNothing);
    expect(find.byKey(const ValueKey('reject-d')), findsNothing);
  });

  testWidgets('an approved ONG can be reverted from its details', (
    tester,
  ) async {
    final provider = await _pump(
      tester,
      pending: [
        buildOng(
          id: 'c',
          name: 'ONG Aprovada',
          status: RegistrationStatus.approved,
        ),
      ],
    );

    await tester.tap(find.text('Aprovada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ONG Aprovada'));
    await tester.pumpAndSettle();

    // Only the revert (reject) action is offered; no approve button.
    expect(find.text('Reverter aprovação'), findsOneWidget);
    expect(find.text('Aprovar cadastro'), findsNothing);
    expect(find.text('Reaprovar cadastro'), findsNothing);

    await tester.tap(find.text('Reverter aprovação'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(provider.rejectedIds, ['c']);
    expect(find.byType(AdminOngDetailPage), findsNothing);
  });

  testWidgets('a rejected ONG can be re-approved from its details', (
    tester,
  ) async {
    final provider = await _pump(
      tester,
      pending: [
        buildOng(
          id: 'd',
          name: 'ONG Rejeitada',
          status: RegistrationStatus.rejected,
        ),
      ],
    );

    await tester.tap(find.text('Rejeitada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ONG Rejeitada'));
    await tester.pumpAndSettle();

    // Only the re-approve action is offered; no reject button.
    expect(find.text('Reaprovar cadastro'), findsOneWidget);
    expect(find.text('Rejeitar cadastro'), findsNothing);
    expect(find.text('Reverter aprovação'), findsNothing);

    await tester.tap(find.text('Reaprovar cadastro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(provider.approvedIds, ['d']);
    expect(find.byType(AdminOngDetailPage), findsNothing);
  });
}
