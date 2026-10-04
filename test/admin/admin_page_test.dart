import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/admin/admin_ong_detail_page.dart';
import 'package:doafacil/admin/admin_page.dart';
import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/user/ong.dart';

import '../support/ong_factory.dart';

class _FakeOngRepository extends OngRepository {
  _FakeOngRepository(this.pending);

  final List<Ong> pending;
  final approvedIds = <String>[];
  final rejectedIds = <String>[];

  @override
  Future<List<Ong>> fetchPendingOngs() async => List.of(pending);

  @override
  Future<void> approveOng(String id) async {
    approvedIds.add(id);
    pending.removeWhere((ong) => ong.id == id);
  }

  @override
  Future<void> rejectOng(String id) async {
    rejectedIds.add(id);
    pending.removeWhere((ong) => ong.id == id);
  }
}

Future<_FakeOngRepository> _pump(
  WidgetTester tester, {
  List<Ong>? pending,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = _FakeOngRepository(
    pending ??
        [
          buildOng(id: 'a', name: 'ONG Alfa'),
          buildOng(id: 'b', name: 'ONG Beta'),
        ],
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: AdminPage(ongRepository: repository)),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('lists every pending ONG with its registration data', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Cadastros pendentes'), findsOneWidget);
    expect(find.text('ONG Alfa'), findsOneWidget);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('CNPJ 12.345.678/0001-90'), findsNWidgets(2));
    expect(find.byKey(const ValueKey('approve-a')), findsOneWidget);
  });

  testWidgets('approving asks for confirmation and removes the ONG', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('approve-a')));
    await tester.pumpAndSettle();
    expect(find.text('Aprovar ONG?'), findsOneWidget);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(repository.approvedIds, ['a']);
    expect(find.text('ONG Alfa'), findsNothing);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('ONG Alfa aprovada'), findsOneWidget);
  });

  testWidgets('cancelling the confirmation keeps the ONG pending', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('approve-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repository.approvedIds, isEmpty);
    expect(find.text('ONG Alfa'), findsOneWidget);
  });

  testWidgets('shows an empty state when nothing is pending', (tester) async {
    await _pump(tester, pending: []);

    expect(find.text('Nenhuma ONG pendente de aprovação.'), findsOneWidget);
  });

  testWidgets('approving the last ONG shows the empty state', (tester) async {
    await _pump(
      tester,
      pending: [buildOng(id: 'a', name: 'ONG Alfa')],
    );

    await tester.tap(find.byKey(const ValueKey('approve-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma ONG pendente de aprovação.'), findsOneWidget);
  });

  testWidgets('tapping a card opens the full registration details', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminOngDetailPage), findsOneWidget);
    for (final text in [
      'ONG Alfa',
      'Pendente',
      '12.345.678/0001-90', // CNPJ
      'a', // registration id
      'a@example.org',
      '+5519999990000',
      'Rua Teste, 1',
      'Campinas',
      'SP',
      '13000-000',
      'Chave aleatória',
      'a-pix',
      'Descrição de ONG Alfa',
      'Saúde',
      'Medicamentos',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Aprovar cadastro'), findsOneWidget);
    expect(find.text('Rejeitar cadastro'), findsOneWidget);
  });

  testWidgets('tapping "Aprovar" on a card does not open the details', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('approve-a')));
    await tester.pumpAndSettle();

    expect(find.byType(AdminOngDetailPage), findsNothing);
    expect(find.text('Aprovar ONG?'), findsOneWidget);
  });

  testWidgets('approving from the details returns to the updated list', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprovar cadastro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(repository.approvedIds, ['a']);
    expect(find.byType(AdminOngDetailPage), findsNothing);
    expect(find.text('ONG Alfa'), findsNothing);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('ONG Alfa aprovada'), findsOneWidget);
  });

  testWidgets('going back from the details keeps the ONG pending', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(repository.approvedIds, isEmpty);
    expect(find.text('ONG Alfa'), findsOneWidget);
  });

  testWidgets('every card offers both Aprovar and Rejeitar', (tester) async {
    await _pump(tester);

    expect(find.text('Aprovar'), findsNWidgets(2));
    expect(find.text('Rejeitar'), findsNWidgets(2));
  });

  testWidgets('rejecting asks for confirmation and removes the ONG', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('reject-a')));
    await tester.pumpAndSettle();
    expect(find.text('Rejeitar cadastro?'), findsOneWidget);
    expect(repository.rejectedIds, isEmpty);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(repository.rejectedIds, ['a']);
    expect(repository.approvedIds, isEmpty);
    expect(find.text('ONG Alfa'), findsNothing);
    expect(find.text('ONG Beta'), findsOneWidget);
    expect(find.text('ONG Alfa rejeitada'), findsOneWidget);
  });

  testWidgets('cancelling the rejection keeps the ONG pending', (tester) async {
    final repository = await _pump(tester);

    await tester.tap(find.byKey(const ValueKey('reject-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repository.rejectedIds, isEmpty);
    expect(find.text('ONG Alfa'), findsOneWidget);
  });

  testWidgets('rejecting from the details returns to the updated list', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejeitar cadastro'));
    await tester.pumpAndSettle();
    expect(find.text('Rejeitar cadastro?'), findsOneWidget);
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(repository.rejectedIds, ['a']);
    expect(find.byType(AdminOngDetailPage), findsNothing);
    expect(find.text('ONG Alfa'), findsNothing);
    expect(find.text('ONG Alfa rejeitada'), findsOneWidget);
  });

  testWidgets('cancelling a decision on the details stays on that page', (
    tester,
  ) async {
    final repository = await _pump(tester);

    await tester.tap(find.text('ONG Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aprovar cadastro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repository.approvedIds, isEmpty);
    expect(find.byType(AdminOngDetailPage), findsOneWidget);
  });
}
