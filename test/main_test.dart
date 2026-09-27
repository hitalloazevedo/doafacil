import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/main.dart';
import 'package:doafacil/login_page.dart';
import 'package:doafacil/navigation/app_shell.dart';

void main() {
  testWidgets('MainApp opens on the AppShell', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('navigating to / shows the LoginPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    final context = tester.element(find.byType(AppShell));
    Navigator.pushNamed(context, '/');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
