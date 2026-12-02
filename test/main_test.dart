import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/login_page.dart';
import 'package:doafacil/main.dart';
import 'package:doafacil/navigation/app_shell.dart';

import 'support/fake_data_providers.dart';

void main() {
  testWidgets('MainApp opens on the public AppShell', (tester) async {
    await tester.pumpWidget(
      MainApp(
        authDataProvider: FakeAuthDataProvider(),
        ongDataProvider: FakeOngDataProvider(),
        donationDataProvider: FakeDonationDataProvider(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('navigating to / shows the LoginPage', (tester) async {
    await tester.pumpWidget(
      MainApp(
        authDataProvider: FakeAuthDataProvider(),
        ongDataProvider: FakeOngDataProvider(),
        donationDataProvider: FakeDonationDataProvider(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AppShell));
    Navigator.pushNamed(context, '/');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
