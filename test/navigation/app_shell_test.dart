import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/donate/donate_page.dart';
import 'package:doafacil/donations/donations_page.dart';
import 'package:doafacil/home/home_page.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:doafacil/profile/profile_page.dart';
import 'package:doafacil/search/search_page.dart';

void main() {
  testWidgets('renders the bottom nav bar and all five pages', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));

    expect(find.byType(AppBottomNavBar), findsOneWidget);
    expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
    expect(find.byType(SearchPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(DonatePage, skipOffstage: false), findsOneWidget);
    expect(find.byType(DonationsPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(ProfilePage, skipOffstage: false), findsOneWidget);
  });

  testWidgets('starts on the first tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));

    final navBar = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(navBar.currentIndex, 0);
  });

  testWidgets('tapping a nav item switches the selected tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));

    await tester.tap(find.text(AppBottomNavBar.items[2].label));
    await tester.pump();

    final navBar = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(navBar.currentIndex, 2);
  });

  testWidgets('shows the login button only on the home tab', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppShell()));

    expect(find.text('Entrar'), findsOneWidget);

    await tester.tap(find.text(AppBottomNavBar.items[2].label));
    await tester.pump();

    expect(find.text('Entrar'), findsNothing);
  });

  testWidgets('tapping "Ver todas" on home switches to the search tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AppShell()));

    await tester.tap(find.text('Ver todas'));
    await tester.pump();

    final navBar = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(navBar.currentIndex, 1);
  });
}
