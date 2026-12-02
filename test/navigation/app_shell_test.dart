import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/bloc/auth_bloc.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/donations/donations_page.dart';
import 'package:doafacil/home/home_page.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:doafacil/profile/profile_page.dart';
import 'package:doafacil/search/search_page.dart';

import '../support/fake_data_providers.dart';

void main() {
  testWidgets(
    'public home displays app purpose immediately and prompts auth only on personal tabs',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestApp(home: const AppShell()));
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavBar), findsOneWidget);
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('Como funciona o DoaFácil'), findsOneWidget);
      expect(find.text('Explore por Causa'), findsOneWidget);
      expect(find.text('Entrar'), findsOneWidget);

      await tester.tap(find.text('Doações'));
      await tester.pumpAndSettle();
      expect(find.text('Acompanhe suas doações'), findsOneWidget);
    },
  );

  testWidgets('authenticated donor renders personal donations tab', (
    tester,
  ) async {
    final donorAuth = AuthState(
      status: AuthStatus.authenticated,
      session: AuthSessionData(
        userType: UserType.donor,
        donor: buildTestDonor(),
        token: 'jwt',
      ),
    );

    await tester.pumpWidget(
      buildTestApp(home: const AppShell(), authState: donorAuth),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
    expect(find.byType(SearchPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(DonationsPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(ProfilePage, skipOffstage: false), findsOneWidget);
    expect(find.text('Entrar'), findsNothing);

    await tester.tap(find.text('Doações'));
    await tester.pumpAndSettle();
    expect(find.text('Minhas Doações'), findsOneWidget);
  });

  testWidgets('tapping "Ver todas" on home switches to the search tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestApp(home: const AppShell()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver todas'));
    await tester.pump();

    final navBar = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(navBar.currentIndex, 1);
  });
}
