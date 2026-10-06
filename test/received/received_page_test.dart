import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/donation_repository.dart';
import 'package:doafacil/core/data/mock_donations.dart';
import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/user/user.dart';
import 'package:doafacil/core/session/app_session.dart';
import 'package:doafacil/received/received_page.dart';
import 'package:doafacil/received/widgets/received_donation_card.dart';

void main() {
  late DonationRepository repository;
  late AppSession session;

  setUp(() {
    final now = DateTime(2026, 10, 15, 12);
    repository = DonationRepository(
      clock: () => now,
      seed: buildMockItemDonations(now),
    );
    session = AppSession(role: UserType.ong);
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    DonationRepository? donations,
  }) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReceivedPage(
            session: session,
            donationRepository: donations ?? repository,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the panel title and active donations for the mock ONG', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Painel de Doações'), findsOneWidget);
    expect(find.text('Ativos'), findsOneWidget);
    expect(find.text('Recebidos'), findsOneWidget);
    expect(find.text('Maria Silva'), findsOneWidget);
    expect(find.text('Aguardando'), findsWidgets);
    expect(find.text('M8-K2'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('João Souza'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('João Souza'), findsOneWidget);
    expect(find.text('J2-X9'), findsOneWidget);
  });

  testWidgets('switching to Recebidos lists completed donations', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Recebidos'));
    await tester.pump();

    expect(find.text('Doações recebidas'), findsOneWidget);
    expect(find.text('Recebido'), findsWidgets);
    expect(find.textContaining('Recebido em'), findsWidgets);
    // Pending confirmation codes leave the list.
    expect(find.text('M8-K2'), findsNothing);
  });

  testWidgets('empty filter shows a friendly message', (tester) async {
    await pumpPage(tester, donations: DonationRepository(seed: const []));

    expect(find.text('Nenhuma doação neste filtro.'), findsOneWidget);
  });

  test('statsForOng counts pending and completed in the month', () {
    final stats = repository.statsForOng(
      AppSession.mockOngId,
      DateTime(2026, 10, 15),
    );
    expect(stats.pendingCount, greaterThanOrEqualTo(2));
    expect(stats.completedThisMonth, greaterThanOrEqualTo(1));
  });

  test('donorNameFor resolves mock names without UI importing mocks', () {
    expect(repository.donorNameFor('donor-maria'), 'Maria Silva');
    expect(repository.donorNameFor('unknown'), 'Doador');
  });

  testWidgets('ReceivedDonationCard survives an empty donor name', (
    tester,
  ) async {
    final donation = repository
        .itemDonationsForOng(AppSession.mockOngId)
        .firstWhere((d) => d.status == DonationStatus.pending);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReceivedDonationCard(
            donation: donation,
            donorName: '',
            confirmationCode: 'ABCD',
          ),
        ),
      ),
    );

    expect(find.text('?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
