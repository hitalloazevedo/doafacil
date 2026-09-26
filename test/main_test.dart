import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/main.dart';
import 'package:doafacil/login_page.dart';

void main() {
  testWidgets('MainApp opens on the LoginPage', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
