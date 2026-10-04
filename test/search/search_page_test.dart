import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/search/search_page.dart';
import 'package:doafacil/search/widgets/cause_filter_chip.dart';

Ong _ong({
  required String id,
  required String name,
  required String description,
  required List<Cause> causes,
}) {
  return Ong(
    id: id,
    email: '$id@example.org',
    name: name,
    taxID: '12.345.678/0001-90',
    address: Address(
      street: 'Rua Teste, 1',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13000-000',
    ),
    causes: causes,
    acceptedCategories: const [ItemDonationCategory.food],
    description: description,
    coverImageUrl: 'https://example.org/cover.png',
    registrationStatus: RegistrationStatus.approved,
    whatsappNumber: '+5519999990000',
    pixKey: id,
    pixKeyType: PixKeyType.random,
    featured: false,
  );
}

class _FakeOngRepository extends OngRepository {
  const _FakeOngRepository();

  static final _ongs = [
    _ong(
      id: 'mesa-solidaria',
      name: 'Mesa Solidária',
      description:
          'Garantindo segurança alimentar para famílias em situação de '
          'vulnerabilidade extrema na região.',
      causes: [Cause.hunger],
    ),
    _ong(
      id: 'agasalho-acolhedor',
      name: 'Agasalho Acolhedor',
      description:
          'Coleta e distribuição de roupas de frio, cobertores e calçados '
          'para pessoas em situação de rua.',
      causes: [Cause.homelessness],
    ),
    _ong(
      id: 'espaco-crianca-feliz',
      name: 'Espaço Criança Feliz',
      description:
          'Apoio educacional e recreativo no contraturno escolar para '
          'crianças de comunidades carentes.',
      causes: [Cause.children, Cause.education],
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

    await tester.enterText(find.byType(TextField), 'rua');
    await tester.pump();

    expect(find.text('Nenhuma ONG encontrada.'), findsOneWidget);
  });

  testWidgets('filters ONGs by selected cause', (tester) async {
    await pumpSearchPage(tester);

    await tester.tap(findCauseChip('Situação de Rua'));
    await tester.pump();

    expect(find.text('Agasalho Acolhedor'), findsOneWidget);
    expect(find.text('Mesa Solidária'), findsNothing);
    expect(find.text('Espaço Criança Feliz'), findsNothing);
  });

  testWidgets('selecting "Todos" shows every ONG again', (tester) async {
    await pumpSearchPage(tester);

    await tester.tap(findCauseChip('Situação de Rua'));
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
