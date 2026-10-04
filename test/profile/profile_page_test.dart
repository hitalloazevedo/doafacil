import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/admin/admin_page.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/session/app_session.dart';
import 'package:doafacil/donations/donations_page.dart';
import 'package:doafacil/home/home_page.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/profile/profile_page.dart';
import 'package:doafacil/search/search_page.dart';

Future<AppSession> _pumpShell(WidgetTester tester, {UserType? role}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final session = AppSession(role: role ?? UserType.donor);
  await tester.pumpWidget(MaterialApp(home: AppShell(session: session)));
  return session;
}

Future<void> _openProfileAndPick(WidgetTester tester, String roleLabel) async {
  await tester.tap(find.text('Perfil'));
  await tester.pump();
  await tester.tap(find.text(roleLabel));
  await tester.pump();
}

List<String> _navLabels(WidgetTester tester) => [
  for (final item in [
    'Início',
    'Buscar',
    'Doações',
    'Perfil',
    'Minha ONG',
    'Recebidas',
    'Cadastros',
  ])
    if (find.text(item).evaluate().isNotEmpty) item,
];

void main() {
  testWidgets(
    'the profile tab lists the three roles with the current one selected',
    (tester) async {
      await _pumpShell(tester);
      await tester.tap(find.text('Perfil'));
      await tester.pump();

      expect(find.text('Tipo de perfil'), findsOneWidget);
      expect(find.text('Doador'), findsOneWidget);
      expect(find.text('ONG'), findsOneWidget);
      expect(find.text('Administrador'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    },
  );

  testWidgets('donor has home, search, donations and profile', (tester) async {
    await _pumpShell(tester);

    expect(_navLabels(tester), ['Início', 'Buscar', 'Doações', 'Perfil']);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(SearchPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(DonationsPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(AdminPage, skipOffstage: false), findsNothing);
  });

  testWidgets('picking Administrador swaps the tabs for the admin ones', (
    tester,
  ) async {
    final session = await _pumpShell(tester);

    await _openProfileAndPick(tester, 'Administrador');

    expect(session.role, UserType.admin);
    expect(_navLabels(tester), ['Perfil', 'Cadastros']);
    expect(find.byType(AdminPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(SearchPage, skipOffstage: false), findsNothing);
    // Stays on the profile tab, which is the last one.
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('picking ONG shows the ONG tabs and hides donor features', (
    tester,
  ) async {
    await _pumpShell(tester);

    await _openProfileAndPick(tester, 'ONG');

    expect(_navLabels(tester), ['Perfil', 'Minha ONG', 'Recebidas']);
    expect(find.byType(SearchPage, skipOffstage: false), findsNothing);
    expect(find.byType(AdminPage, skipOffstage: false), findsNothing);
  });

  testWidgets('the admin can switch back to donor', (tester) async {
    final session = await _pumpShell(tester, role: UserType.admin);

    await tester.tap(find.text('Perfil'));
    await tester.pump();
    await tester.tap(find.text('Doador'));
    await tester.pump();

    expect(session.role, UserType.donor);
    expect(_navLabels(tester), ['Início', 'Buscar', 'Doações', 'Perfil']);
  });

  testWidgets('"Entrar" is only offered to donors on the home tab', (
    tester,
  ) async {
    await _pumpShell(tester);
    expect(find.text('Entrar'), findsOneWidget);

    await _openProfileAndPick(tester, 'ONG');
    await tester.tap(find.text('Minha ONG').first);
    await tester.pump();

    expect(find.text('Entrar'), findsNothing);
  });
}
