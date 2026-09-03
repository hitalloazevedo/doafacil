import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/main.dart';

void main() {
  testWidgets('MainApp shows Hello World text', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Hello World!'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
