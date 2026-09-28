import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/ong.dart';
import 'package:doafacil/search/search_page.dart';
import 'package:doafacil/search/widgets/cause_filter_chip.dart';

class _FakeOngRepository extends OngRepository {
  const _FakeOngRepository();

  static const _ongs = [
    Ong(
      id: 'mesa-solidaria',
      name: 'Mesa Solidária',
      description:
          'Garantindo segurança alimentar para famílias em situação de '
          'vulnerabilidade extrema na região.',
      causes: ['Alimentos', 'Higiene'],
    ),
    Ong(
      id: 'agasalho-acolhedor',
      name: 'Agasalho Acolhedor',
      description:
          'Coleta e distribuição de roupas de frio, cobertores e calçados '
          'para pessoas em situação de rua.',
      causes: ['Roupas', 'Calçados'],
    ),
    Ong(
      id: 'espaco-crianca-feliz',
      name: 'Espaço Criança Feliz',
      description:
          'Apoio educacional e recreativo no contraturno escolar para '
          'crianças de comunidades carentes.',
      causes: ['Brinquedos', 'Livros'],
    ),
  ];

  @override
  Future<List<Ong>> fetchOngs() async => _ongs;
}

Finder findCauseChip(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(CauseFilterChip));

void main() {
  Future<void> pumpSearchPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SearchPage(ongRepository: _FakeOngRepository())),
      ),
    );
    await tester.pump();
  }

  testWidgets('lists all ONGs by default', (tester) async {
    await pumpSearchPage(tester);

    expect(find.text('Mesa Solidária'), findsOneWidget);
    expect(find.text('Agasalho Acolhedor'), findsOneWidget);
    expect(find.text('Espaço Criança Feliz'), findsOneWidget);
  });

  testWidgets('filters ONGs by name search', (tester) async {
    await pumpSearchPage(tester);

    await tester.enterText(find.byType(TextField), 'agasalho');
    await tester.pump();

    expect(find.text('Agasalho Acolhedor'), findsOneWidget);
    expect(find.text('Mesa Solidária'), findsNothing);
    expect(find.text('Espaço Criança Feliz'), findsNothing);
  });

  testWidgets('search by name does not match on cause', (tester) async {
    await pumpSearchPage(tester);

    await tester.enterText(find.byType(TextField), 'alimentos');
    await tester.pump();

    expect(find.text('Nenhuma ONG encontrada.'), findsOneWidget);
  });

  testWidgets('filters ONGs by selected cause', (tester) async {
    await pumpSearchPage(tester);

    await tester.tap(findCauseChip('Roupas'));
    await tester.pump();

    expect(find.text('Agasalho Acolhedor'), findsOneWidget);
    expect(find.text('Mesa Solidária'), findsNothing);
    expect(find.text('Espaço Criança Feliz'), findsNothing);
  });

  testWidgets('selecting "Todos" shows every ONG again', (tester) async {
    await pumpSearchPage(tester);

    await tester.tap(findCauseChip('Roupas'));
    await tester.pump();
    await tester.tap(findCauseChip('Todos'));
    await tester.pump();

    expect(find.text('Mesa Solidária'), findsOneWidget);
    expect(find.text('Agasalho Acolhedor'), findsOneWidget);
    expect(find.text('Espaço Criança Feliz'), findsOneWidget);
  });

  testWidgets('shows empty state when no ONG matches', (tester) async {
    await pumpSearchPage(tester);

    await tester.enterText(find.byType(TextField), 'ong inexistente');
    await tester.pump();

    expect(find.text('Nenhuma ONG encontrada.'), findsOneWidget);
  });
}
