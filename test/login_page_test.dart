import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
