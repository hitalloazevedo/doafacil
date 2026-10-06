import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/user/ong.dart';
import 'package:doafacil/core/theme/cause_ui.dart';
import 'package:doafacil/donate/item_donation_page.dart';
import 'package:doafacil/donate/item_donation_registered_page.dart';
import 'package:doafacil/donate/pix_donation_page.dart';
import 'package:doafacil/navigation/app_shell.dart';
import 'package:doafacil/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:doafacil/ong_detail/ong_detail_page.dart';
import 'package:doafacil/search/search_page.dart';

void main() {
  // Asset loading does real I/O, which never completes under fake async, so
  // each wait gives the real event loop a moment before settling the frames.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<List<Ong>> useTallScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    return (await tester.runAsync(() => OngRepository().fetchOngs()))!;
  }

  testWidgets('tapping an ONG in search opens its details', (tester) async {
    final ongs = await useTallScreen(tester);
    final ong = ongs.firstWhere((o) => o.id == 'mesa-solidaria');

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SearchPage())),
    );
    await settle(tester);

    await tester.tap(find.text(ong.name));
    await settle(tester);

    expect(find.byType(OngDetailPage), findsOneWidget);
    expect(find.text(ong.name), findsOneWidget);
    expect(
      find.text('${ong.address.city}, ${ong.address.state}'),
      findsOneWidget,
    );
    expect(find.text('Aceitamos'), findsOneWidget);
    expect(find.text('Causas apoiadas'), findsOneWidget);
    for (final cause in ong.causes) {
      expect(find.text(cause.label), findsOneWidget);
    }
    expect(find.text('Sobre Nós'), findsOneWidget);
    expect(find.text(ong.description), findsOneWidget);
    expect(find.text('Impacto no Mês (Transparência)'), findsOneWidget);
    expect(find.text('Onde Estamos'), findsOneWidget);
    expect(find.text('Doar Item'), findsOneWidget);
    expect(find.text('Doar Dinheiro'), findsOneWidget);
  });

  testWidgets('back arrow returns to the search list', (tester) async {
    await useTallScreen(tester);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SearchPage())),
    );
    await settle(tester);
    await tester.tap(find.text('Mesa Solidária'));
    await settle(tester);

    await tester.pageBack();
    await settle(tester);

    expect(find.byType(OngDetailPage), findsNothing);
    expect(find.byType(SearchPage), findsOneWidget);
  });

  testWidgets('bottom nav on the details page switches the shell tab', (
    tester,
  ) async {
    await useTallScreen(tester);

    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    await settle(tester);
    await tester.tap(find.text(AppBottomNavBar.items[1].label));
    await settle(tester);
    await tester.tap(find.text('Mesa Solidária'));
    await settle(tester);

    await tester.tap(find.text(AppBottomNavBar.items[3].label));
    await settle(tester);

    expect(find.byType(OngDetailPage), findsNothing);
    final navBar = tester.widget<AppBottomNavBar>(find.byType(AppBottomNavBar));
    expect(navBar.currentIndex, 3);
  });

  testWidgets('"Ver Perfil" on a featured card opens the details', (
    tester,
  ) async {
    await useTallScreen(tester);

    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    await settle(tester);

    await tester.tap(find.text('Ver Perfil').first);
    await settle(tester);

    expect(find.byType(OngDetailPage), findsOneWidget);
  });

  testWidgets(
    '"Doar Item" on the details page opens the item form for that ONG',
    (tester) async {
      await useTallScreen(tester);

      await tester.pumpWidget(const MaterialApp(home: AppShell()));
      await settle(tester);
      await tester.tap(find.text(AppBottomNavBar.items[1].label));
      await settle(tester);
      await tester.tap(find.text('Mesa Solidária'));
      await settle(tester);

      await tester.tap(find.text('Doar Item'));
      await tester.pumpAndSettle();

      expect(find.byType(ItemDonationPage), findsOneWidget);
      // "Mesa Solidária" accepts Alimentos and Higiene only.
      expect(find.text('Alimentos'), findsOneWidget);
      expect(find.text('Higiene'), findsOneWidget);
      expect(find.text('Roupas'), findsNothing);
    },
  );

  testWidgets('"Doar Dinheiro" on the details page opens the Pix page', (
    tester,
  ) async {
    await useTallScreen(tester);

    await tester.pumpWidget(const MaterialApp(home: AppShell()));
    await settle(tester);
    await tester.tap(find.text(AppBottomNavBar.items[1].label));
    await settle(tester);
    await tester.tap(find.text('Mesa Solidária'));
    await settle(tester);

    await tester.tap(find.text('Doar Dinheiro'));
    await tester.pumpAndSettle();

    expect(find.byType(PixDonationPage), findsOneWidget);
  });

  testWidgets(
    'after registering an item, "Ir para Minhas Doações" opens that tab',
    (tester) async {
      await useTallScreen(tester);

      await tester.pumpWidget(const MaterialApp(home: AppShell()));
      await settle(tester);
      await tester.tap(find.text(AppBottomNavBar.items[1].label));
      await settle(tester);
      await tester.tap(find.text('Mesa Solidária'));
      await settle(tester);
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

      expect(find.byType(OngDetailPage), findsNothing);
      expect(find.byType(ItemDonationPage), findsNothing);
      final navBar = tester.widget<AppBottomNavBar>(
        find.byType(AppBottomNavBar),
      );
      expect(navBar.currentIndex, 2);
    },
  );
}
