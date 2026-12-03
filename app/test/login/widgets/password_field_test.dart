import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/login/widgets/password_field.dart';

void main() {
  Widget wrap(Widget child, GlobalKey<FormState> formKey) {
    return MaterialApp(
      home: Scaffold(
        body: Form(key: formKey, child: child),
      ),
    );
  }

  testWidgets('starts obscured and toggles visibility on icon tap', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    await tester.pumpWidget(
      wrap(PasswordField(controller: controller), formKey),
    );

    expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    expect(find.byIcon(Icons.visibility), findsNothing);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isTrue,
    );

    await tester.tap(find.byIcon(Icons.visibility_off));
    await tester.pump();

    expect(find.byIcon(Icons.visibility), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isFalse,
    );
  });

  testWidgets('validator rejects an empty password', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    await tester.pumpWidget(
      wrap(PasswordField(controller: controller), formKey),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Informe sua senha'), findsOneWidget);
  });

  testWidgets('validator accepts a non-empty password', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'secret');

    await tester.pumpWidget(
      wrap(PasswordField(controller: controller), formKey),
    );

    expect(formKey.currentState!.validate(), isTrue);
  });
}
