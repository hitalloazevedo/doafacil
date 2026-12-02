import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/login/widgets/email_field.dart';

void main() {
  Widget wrap(Widget child, GlobalKey<FormState> formKey) {
    return MaterialApp(
      home: Scaffold(
        body: Form(key: formKey, child: child),
      ),
    );
  }

  testWidgets('validator rejects an empty e-mail', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    await tester.pumpWidget(wrap(EmailField(controller: controller), formKey));

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Informe seu e-mail'), findsOneWidget);
  });

  testWidgets('validator rejects a value without @', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'not-an-email');

    await tester.pumpWidget(wrap(EmailField(controller: controller), formKey));

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('E-mail inválido'), findsOneWidget);
  });

  testWidgets('validator accepts a value with @', (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'user@example.com');

    await tester.pumpWidget(wrap(EmailField(controller: controller), formKey));

    expect(formKey.currentState!.validate(), isTrue);
  });
}
