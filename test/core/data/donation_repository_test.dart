import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/donation_repository.dart';
import 'package:doafacil/core/data/mock_donations.dart';
import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/donation/donation.dart';
import 'package:doafacil/core/models/donation/item_donation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late DonationRepository repository;

  setUp(() {
    now = DateTime(2026, 10, 4, 12);
    repository = DonationRepository(clock: () => now, newCode: () => 'A4B2');
  });

  Future<ItemDonation> createDonation() => repository.createItemDonation(
    ongId: 'ong-1',
    category: ItemDonationCategory.food,
    description: 'Cesta básica',
  );

  test('a correct code completes the donation', () async {
    final donation = await createDonation();
    now = now.add(const Duration(hours: 3));

    final result = await repository.confirmDelivery(donation.id, ' a4b2 ');

    expect(result, DeliveryCodeResult.confirmed);
    final saved = repository.itemDonations.single;
    expect(saved.status, DonationStatus.completed);
    expect(saved.completedAt, now);
  });

  test('a wrong code is rejected and the donation stays pending', () async {
    final donation = await createDonation();

    final result = await repository.confirmDelivery(donation.id, 'ZZZZ');

    expect(result, DeliveryCodeResult.wrongCode);
    expect(repository.itemDonations.single.status, DonationStatus.pending);
  });

  test('too many wrong attempts lock the code, even a correct one', () async {
    final donation = await createDonation();

    for (var i = 1; i < DonationRepository.maxFailedAttempts; i++) {
      expect(
        await repository.confirmDelivery(donation.id, 'ZZZZ'),
        DeliveryCodeResult.wrongCode,
      );
    }
    expect(
      await repository.confirmDelivery(donation.id, 'ZZZZ'),
      DeliveryCodeResult.tooManyAttempts,
    );
    expect(
      await repository.confirmDelivery(donation.id, 'A4B2'),
      DeliveryCodeResult.tooManyAttempts,
    );
    expect(repository.itemDonations.single.status, DonationStatus.pending);
  });

  test('the code expires after a week', () async {
    final donation = await createDonation();
    now = now.add(const Duration(days: 7));

    final result = await repository.confirmDelivery(donation.id, 'A4B2');

    expect(result, DeliveryCodeResult.expired);
    expect(repository.itemDonations.single.status, DonationStatus.pending);
  });

  test('cancelling records who and when, and kills the code', () async {
    final donation = await createDonation();
    now = now.add(const Duration(hours: 1));

    await repository.cancelItemDonation(donation.id);

    final saved = repository.itemDonations.single;
    expect(saved.status, DonationStatus.canceled);
    expect(saved.canceledBy, CancelActor.donor);
    expect(saved.canceledAt, now);
    expect(
      await repository.confirmDelivery(donation.id, 'A4B2'),
      DeliveryCodeResult.expired,
    );
  });

  test('a completed donation cannot be cancelled', () async {
    final donation = await createDonation();
    await repository.confirmDelivery(donation.id, 'A4B2');

    await repository.cancelItemDonation(donation.id);

    expect(repository.itemDonations.single.status, DonationStatus.completed);
  });

  test('listeners are notified when a donation changes', () async {
    var notifications = 0;
    repository.addListener(() => notifications++);

    final donation = await createDonation();
    await repository.confirmDelivery(donation.id, 'A4B2');

    expect(notifications, 2);
  });

  group('mock history', () {
    late DonationRepository seeded;

    setUp(() {
      seeded = DonationRepository(seed: buildMockItemDonations(DateTime.now()));
    });

    test('has pending, delivered and canceled donations', () {
      final byStatus = {
        for (final status in DonationStatus.values)
          status: seeded.itemDonations.where((d) => d.status == status).length,
      };

      expect(byStatus[DonationStatus.pending], 5);
      expect(byStatus[DonationStatus.completed], 5);
      expect(byStatus[DonationStatus.canceled], 1);
    });

    test('canceled and completed ones carry their dates', () {
      for (final donation in seeded.itemDonations) {
        switch (donation.status) {
          case DonationStatus.completed:
            expect(donation.completedAt, isNotNull);
          case DonationStatus.canceled:
            expect(donation.canceledAt, isNotNull);
            expect(donation.canceledBy, CancelActor.donor);
          case DonationStatus.pending:
            expect(donation.completedAt, isNull);
        }
      }
    });

    test('a pending mock completes with its documented code', () async {
      final result = await seeded.confirmDelivery('mock-pending-1', 'A4B2');

      expect(result, DeliveryCodeResult.confirmed);
      expect(
        seeded.itemDonations.firstWhere((d) => d.id == 'mock-pending-1').status,
        DonationStatus.completed,
      );
    });

    test('a wrong code does not complete a pending mock', () async {
      expect(
        await seeded.confirmDelivery('mock-pending-2', 'A4B2'),
        DeliveryCodeResult.wrongCode,
      );
    });

    test('mocks only refer to ONGs that exist and are approved', () async {
      final ongs = await OngRepository().fetchOngs();
      final ids = ongs.map((o) => o.id).toSet();

      for (final donation in seeded.itemDonations) {
        expect(ids, contains(donation.ongId), reason: donation.id);
      }
    });
  });

  group('ongsHelpedInMonth', () {
    test('counts distinct ONGs delivered to in the month', () async {
      final clock = DateTime(2026, 10, 15, 12);
      final seeded = DonationRepository(
        clock: () => clock,
        seed: buildMockItemDonations(clock),
      );
      // Prato Cheio already has completed mocks in the current month.
      expect(seeded.ongsHelpedInMonth(clock), 1);

      await seeded.confirmDelivery(
        'mock-pending-1',
        'A4B2',
      ); // Prato Cheio again
      expect(seeded.ongsHelpedInMonth(clock), 1);

      await seeded.confirmDelivery('mock-pending-3', 'R5T8'); // Amigos
      expect(seeded.ongsHelpedInMonth(clock), 2);
    });

    test('a second delivery to the same ONG is not counted twice', () async {
      final clock = DateTime(2026, 10, 15, 12);
      final repository = DonationRepository(
        clock: () => clock,
        newCode: () => 'A4B2',
      );
      for (var i = 0; i < 2; i++) {
        final donation = await repository.createItemDonation(
          ongId: 'ong-1',
          category: ItemDonationCategory.food,
          description: 'Item $i',
        );
        await repository.confirmDelivery(donation.id, 'A4B2');
      }

      expect(repository.ongsHelpedInMonth(clock), 1);
    });

    test('ignores pending and canceled donations', () async {
      final clock = DateTime(2026, 10, 15, 12);
      final repository = DonationRepository(clock: () => clock);
      final pending = await createWith(repository, 'ong-1');
      final canceled = await createWith(repository, 'ong-2');
      await repository.cancelItemDonation(canceled.id);

      expect(pending.status, DonationStatus.pending);
      expect(repository.ongsHelpedInMonth(clock), 0);
    });
  });
}

Future<ItemDonation> createWith(DonationRepository repository, String ongId) {
  return repository.createItemDonation(
    ongId: ongId,
    category: ItemDonationCategory.food,
    description: 'Item',
  );
}
