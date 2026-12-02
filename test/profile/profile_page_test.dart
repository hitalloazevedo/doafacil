import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/bloc/auth_bloc.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/profile/edit_donor_profile_page.dart';
import 'package:doafacil/profile/profile_page.dart';

import '../support/fake_data_providers.dart';
import '../support/ong_factory.dart';

void main() {
  testWidgets('guest profile displays sign-in and register CTAs', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(home: const Scaffold(body: ProfilePage())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acesse sua conta'), findsOneWidget);
    expect(find.text('Entrar na minha conta'), findsOneWidget);
    expect(find.text('Criar nova conta'), findsOneWidget);
  });

  testWidgets('authenticated donor sees personal data, edit CTA, and logout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final donorState = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionData(
        userType: UserType.donor,
        donor: buildTestDonor(),
        token: 'jwt',
      ),
    );

    await tester.pumpWidget(
      buildTestApp(home: const AppShell(), authState: donorState),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Silva'), findsOneWidget);
    expect(find.text('maria@example.com'), findsOneWidget);
    expect(find.text('Editar Meus Dados'), findsOneWidget);
    expect(find.text('Sair da conta'), findsOneWidget);

    await tester.tap(find.text('Editar Meus Dados'));
    await tester.pumpAndSettle();
    expect(find.byType(EditDonorProfilePage), findsOneWidget);
  });

  testWidgets('pending ONG sees pending registration status on profile', (
    tester,
  ) async {
    final pendingOng = buildOng(
      id: 'ong-pending',
      name: 'Saúde Solidária',
      status: RegistrationStatus.pending,
    );
    final ongState = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionData(
        userType: UserType.ong,
        ong: pendingOng,
        token: 'jwt-ong',
      ),
    );

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: ProfilePage()),
        authState: ongState,
        ongProvider: FakeOngDataProvider(myOng: pendingOng),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saúde Solidária'), findsOneWidget);
    expect(find.text('Pendente'), findsOneWidget);
  });

  testWidgets('logging out returns AppShell to public guest state', (
    tester,
  ) async {
    final adminState = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionData(
        userType: UserType.admin,
        admin: buildTestAdmin(),
        token: 'jwt-admin',
      ),
    );

    await tester.pumpWidget(
      buildTestApp(home: const AppShell(), authState: adminState),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
  });
}
