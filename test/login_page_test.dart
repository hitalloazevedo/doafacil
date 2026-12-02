import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/admin/admin_page.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/login/register_page.dart';
import 'package:doafacil/login_page.dart';
import 'package:doafacil/main.dart';
import 'package:doafacil/navigation/app_shell.dart';

import 'support/fake_data_providers.dart';

void main() {
  testWidgets('renders email/password login and register CTA', (tester) async {
    await tester.pumpWidget(buildTestApp(home: const LoginPage()));

    expect(find.text('Bem-vindo ao DoaFácil'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Criar nova conta (Doador ou ONG)'), findsOneWidget);
  });

  testWidgets('submitting an empty form shows both validation errors', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(home: const LoginPage()));

    await tester.ensureVisible(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.text('Informe seu e-mail'), findsOneWidget);
    expect(find.text('Informe sua senha'), findsOneWidget);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await tester.pumpWidget(buildTestApp(home: const LoginPage()));

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.visibility_off));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  testWidgets('admin login opens AdminPage inside AppShell', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MainApp(
        authDataProvider: FakeAuthDataProvider(),
        ongDataProvider: FakeOngDataProvider(),
        donationDataProvider: FakeDonationDataProvider(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@doafacil.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'admin123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(AdminPage), findsOneWidget);
  });

  testWidgets('invalid credentials show error snackbar and stay on login', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(home: const LoginPage()));

    await tester.enterText(
      find.byType(TextFormField).first,
      'wrong@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'badpass');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('E-mail ou senha inválidos.'), findsOneWidget);
  });

  testWidgets('tapping create account opens RegisterPage with role toggle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp(home: const LoginPage()));

    await tester.tap(find.text('Criar nova conta (Doador ou ONG)'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Sou Doador'), findsOneWidget);
    expect(find.text('Sou ONG'), findsOneWidget);
    expect(UserType.values.length, 3);
  });
}
