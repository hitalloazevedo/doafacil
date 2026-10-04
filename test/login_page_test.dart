import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/admin/admin_page.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/session/app_session.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/login_page.dart';

void main() {
  testWidgets('renders every section of the login screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Bem-vindo ao DoaFácil'), findsOneWidget);
    expect(
      find.text('Entre para continuar ajudando sua comunidade.'),
      findsOneWidget,
    );
    expect(find.text('Entrar com o Google'), findsOneWidget);
    expect(find.text('ou entre com seu e-mail'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.text('Entrar / Cadastrar'), findsOneWidget);
  });

  testWidgets('submitting an empty form shows both validation errors', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.ensureVisible(find.text('Entrar / Cadastrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar / Cadastrar'));
    await tester.pump();

    expect(find.text('Informe seu e-mail'), findsOneWidget);
    expect(find.text('Informe sua senha'), findsOneWidget);
  });

  testWidgets('submitting valid credentials clears validation errors', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.ensureVisible(find.text('Entrar / Cadastrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar / Cadastrar'));
    await tester.pump();

    expect(find.text('Informe seu e-mail'), findsOneWidget);
    expect(find.text('Informe sua senha'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'secret');

    await tester.tap(find.text('Entrar / Cadastrar'));
    await tester.pump();

    expect(find.text('Informe seu e-mail'), findsNothing);
    expect(find.text('Informe sua senha'), findsNothing);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.visibility_off));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  Future<void> submit(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.ensureVisible(find.text('Entrar / Cadastrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar / Cadastrar'));
    await tester.pumpAndSettle();
  }

  testWidgets('admin credentials switch to the admin profile', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = AppSession();

    await tester.pumpWidget(MaterialApp(home: LoginPage(session: session)));
    await submit(tester, 'admin@doafacil.com', 'admin123');

    expect(session.role, UserType.admin);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(AdminPage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('other credentials keep the current profile', (tester) async {
    final session = AppSession();
    await tester.pumpWidget(MaterialApp(home: LoginPage(session: session)));

    await submit(tester, 'user@example.com', 'secret');

    expect(session.role, UserType.donor);
    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(LoginPage), findsOneWidget);
  });
}
