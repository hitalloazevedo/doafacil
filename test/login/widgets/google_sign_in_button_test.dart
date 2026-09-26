import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/login/widgets/google_sign_in_button.dart';

void main() {
  testWidgets('renders label and invokes onPressed when tapped', (
    tester,
  ) async {
    var pressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GoogleSignInButton(onPressed: () => pressed = true),
        ),
      ),
    );

    expect(find.text('Entrar com o Google'), findsOneWidget);

    await tester.tap(find.byType(GoogleSignInButton));
    await tester.pump();

    expect(pressed, isTrue);
  });
}
