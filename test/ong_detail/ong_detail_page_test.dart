import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/bloc/auth_bloc.dart';
import 'package:doafacil/core/data_providers/auth_data_provider.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';
import 'package:doafacil/core/models/shared/address.dart';
import 'package:doafacil/core/models/shared/cause.dart';
import 'package:doafacil/core/models/shared/pix_key_type.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/theme/cause_ui.dart';
import 'package:doafacil/donate/item_donation_page.dart';
import 'package:doafacil/donate/item_donation_registered_page.dart';
import 'package:doafacil/donate/pix_donation_page.dart';
import 'package:doafacil/login_page.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:doafacil/ong_detail/ong_detail_page.dart';
import 'package:doafacil/search/search_page.dart';

import '../support/fake_data_providers.dart';

final _ongs = [
  Ong(
    id: 'prato-cheio',
    email: 'contato@prato-cheio.org',
    name: 'Prato Cheio',
    taxID: '12.345.678/0001-92',
    address: const Address(
      street: 'Av. Brasil, 450',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13010-000',
    ),
    causes: const [Cause.hunger],
    acceptedCategories: const [ItemDonationCategory.food],
    description: 'Distribuição de refeições.',
    coverImageUrl: 'https://example.org/prato.png',
    registrationStatus: RegistrationStatus.approved,
    whatsappNumber: '+5519999990002',
    pixKey: '12.345.678/0001-92',
    pixKeyType: PixKeyType.cnpj,
    featured: true,
    monthlyCompletedDonations: 15,
  ),
  Ong(
    id: 'mesa-solidaria',
    email: 'contato@mesa-solidaria.org',
    name: 'Mesa Solidária',
    taxID: '13.345.678/0001-93',
    address: const Address(
      street: 'Rua da Esperança, 88',
      city: 'Campinas',
      state: 'SP',
      zipCode: '13015-100',
    ),
    causes: const [Cause.hunger],
    acceptedCategories: const [
      ItemDonationCategory.food,
      ItemDonationCategory.hygiene,
    ],
    description: 'Segurança alimentar para famílias.',
    coverImageUrl: 'https://example.org/mesa.png',
    registrationStatus: RegistrationStatus.approved,
    whatsappNumber: '+5519999990003',
    pixKey: 'contato@mesa-solidaria.org',
    pixKeyType: PixKeyType.email,
    featured: false,
    monthlyCompletedDonations: 8,
  ),
];

AuthState _donorAuth() => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSessionData(
    userType: UserType.donor,
    donor: buildTestDonor(),
    token: 'jwt-donor',
  ),
);

void main() {
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('tapping an ONG in search opens its details on public route', (
    tester,
  ) async {
    useTallScreen(tester);
    final ong = _ongs[1];

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: SearchPage()),
        ongProvider: FakeOngDataProvider(ongs: _ongs),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(ong.name));
    await tester.pumpAndSettle();

    expect(find.byType(OngDetailPage), findsOneWidget);
    expect(find.text(ong.name), findsOneWidget);
    expect(
      find.text('${ong.address.city}, ${ong.address.state}'),
      findsOneWidget,
    );
    for (final cause in ong.causes) {
      expect(find.text(cause.label), findsOneWidget);
    }
    expect(find.text('Impacto no Mês (Transparência)'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Doar Item'), findsOneWidget);
    expect(find.text('Doar Dinheiro'), findsOneWidget);
  });

  testWidgets('guest tapping "Doar Item" is prompted with LoginPage', (
    tester,
  ) async {
    useTallScreen(tester);

    await tester.pumpWidget(
      buildTestApp(
        home: const AppShell(),
        ongProvider: FakeOngDataProvider(ongs: _ongs),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver Perfil').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doar Item'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('authenticated donor tapping "Doar Item" opens item form', (
    tester,
  ) async {
    useTallScreen(tester);

    await tester.pumpWidget(
      buildTestApp(
        home: const AppShell(),
        authState: _donorAuth(),
        ongProvider: FakeOngDataProvider(ongs: _ongs),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppBottomNavBar.items[1].label));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mesa Solidária'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doar Item'));
    await tester.pumpAndSettle();

    expect(find.byType(ItemDonationPage), findsOneWidget);
    expect(find.text('Alimentos'), findsOneWidget);
    expect(find.text('Higiene'), findsOneWidget);
    expect(find.text('Roupas'), findsNothing);
  });

  testWidgets('"Doar Dinheiro" works publicly without authentication', (
    tester,
  ) async {
    useTallScreen(tester);

    await tester.pumpWidget(
      buildTestApp(
        home: const AppShell(),
        ongProvider: FakeOngDataProvider(ongs: _ongs),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver Perfil').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doar Dinheiro'));
    await tester.pumpAndSettle();

    expect(find.byType(PixDonationPage), findsOneWidget);
  });

  testWidgets(
    'after registering an item, "Ir para Minhas Doações" opens that tab',
    (tester) async {
      useTallScreen(tester);

      await tester.pumpWidget(
        buildTestApp(
          home: const AppShell(),
          authState: _donorAuth(),
          ongProvider: FakeOngDataProvider(ongs: _ongs),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppBottomNavBar.items[1].label));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mesa Solidária'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Doar Item'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alimentos'));
      await tester.enterText(find.byType(TextField), 'Arroz e feijão');
      await tester.pump();
      await tester.tap(find.text('Confirmar Doação'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemDonationRegisteredPage), findsOneWidget);

      await tester.tap(find.text('Ir para Minhas Doações'));
      await tester.pumpAndSettle();

      final navBar = tester.widget<AppBottomNavBar>(
        find.byType(AppBottomNavBar),
      );
      expect(navBar.currentIndex, 2);
    },
  );
}
