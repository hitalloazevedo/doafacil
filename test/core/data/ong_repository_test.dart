import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';
import 'package:doafacil/core/models/user/ong.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses every ONG in assets/data/ongs.json', () async {
    final ongs = await OngRepository().fetchOngs();

    expect(ongs, isNotEmpty);
    expect(ongs.where((ong) => ong.featured), isNotEmpty);
    for (final ong in ongs) {
      expect(ong.causes, isNotEmpty, reason: ong.name);
      expect(ong.acceptedCategories, isNotEmpty, reason: ong.name);
    }
  });

  test('fetchOngs only returns approved ONGs', () async {
    final ongs = await OngRepository().fetchOngs();

    expect(
      ongs.every((o) => o.registrationStatus == RegistrationStatus.approved),
      isTrue,
    );
  });

  test('fetchPendingOngs returns the ONGs awaiting approval', () async {
    final pending = await OngRepository().fetchPendingOngs();

    expect(pending, isNotEmpty);
    expect(
      pending.every((o) => o.registrationStatus == RegistrationStatus.pending),
      isTrue,
    );
  });

  test('approving an ONG moves it from pending to listed', () async {
    final repository = OngRepository();
    final target = (await repository.fetchPendingOngs()).first;

    await repository.approveOng(target.id);

    final pending = await repository.fetchPendingOngs();
    final listed = await repository.fetchOngs();
    expect(pending.map((o) => o.id), isNot(contains(target.id)));
    expect(listed.map((o) => o.id), contains(target.id));
    expect(
      listed.firstWhere((o) => o.id == target.id).registrationStatus,
      RegistrationStatus.approved,
    );
  });

  test('rejecting an ONG removes it from both pending and listed', () async {
    final repository = OngRepository();
    final target = (await repository.fetchPendingOngs()).first;

    await repository.rejectOng(target.id);

    final pending = await repository.fetchPendingOngs();
    final listed = await repository.fetchOngs();
    expect(pending.map((o) => o.id), isNot(contains(target.id)));
    expect(listed.map((o) => o.id), isNot(contains(target.id)));
  });
}
