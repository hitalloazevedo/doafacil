import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/bloc/auth_bloc.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/my_ong/edit_ong_profile_page.dart';
import 'package:doafacil/my_ong/my_ong_page.dart';

import '../support/fake_data_providers.dart';
import '../support/ong_factory.dart';

void main() {
  late Ong ong;
  late FakeOngDataProvider ongProvider;
  late AuthState ongAuthState;

  setUp(() {
    ong = buildOng(
      id: 'prato-cheio',
      name: 'Prato Cheio',
      status: RegistrationStatus.approved,
    );
    ongProvider = FakeOngDataProvider(myOng: ong);
    ongAuthState = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionData(
        userType: UserType.ong,
        ong: ong,
        token: 'jwt-ong',
      ),
    );
  });

  void setTallViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('shows the ONG profile and edit CTA', (tester) async {
    setTallViewport(tester);
    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: MyOngPage()),
        authState: ongAuthState,
        ongProvider: ongProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prato Cheio'), findsWidgets);
    expect(find.text('Editar Perfil'), findsOneWidget);
    expect(find.textContaining('Descrição de Prato Cheio'), findsOneWidget);
  });

  testWidgets('shows error state when ONG cannot be loaded', (tester) async {
    ongProvider.myOng = null;
    setTallViewport(tester);
    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: MyOngPage()),
        ongProvider: ongProvider,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ONG não encontrada.'), findsOneWidget);
  });

  testWidgets('saving a valid edit updates address via MyOngBloc', (
    tester,
  ) async {
    setTallViewport(tester);
    await tester.pumpWidget(
      buildTestApp(
        home: EditOngProfilePage(ong: ong),
        authState: ongAuthState,
        ongProvider: ongProvider,
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    // email (0), description (1), cep (2), street (3), city (4), state (5)
    await tester.enterText(fields.at(2), '01000-000');
    await tester.enterText(fields.at(3), 'Av. Nova, 100');
    await tester.enterText(fields.at(4), 'São Paulo');
    await tester.enterText(fields.at(5), 'SP');

    await tester.ensureVisible(find.text('Salvar Alterações'));
    await tester.tap(find.text('Salvar Alterações'));
    await tester.pumpAndSettle();

    expect(ongProvider.updateCalled, isTrue);
    expect(ongProvider.myOng!.address.street, 'Av. Nova, 100');
    expect(ongProvider.myOng!.address.city, 'São Paulo');
    expect(ongProvider.myOng!.address.state, 'SP');
    expect(ongProvider.myOng!.address.zipCode, '01000-000');
  });

  testWidgets('failed update keeps the page open and shows error', (
    tester,
  ) async {
    ongProvider.updateShouldFail = true;
    setTallViewport(tester);

    await tester.pumpWidget(
      buildTestApp(
        home: EditOngProfilePage(ong: ong),
        authState: ongAuthState,
        ongProvider: ongProvider,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Salvar Alterações'));
    await tester.tap(find.text('Salvar Alterações'));
    await tester.pumpAndSettle();

    expect(find.byType(EditOngProfilePage), findsOneWidget);
    expect(find.text('Não foi possível salvar o perfil.'), findsOneWidget);
  });
}
