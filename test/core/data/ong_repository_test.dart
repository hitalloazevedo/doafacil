import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/ong_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parses every ONG in assets/data/ongs.json', () async {
    final ongs = await const OngRepository().fetchOngs();

    expect(ongs, isNotEmpty);
    expect(ongs.where((ong) => ong.featured), isNotEmpty);
    for (final ong in ongs) {
      expect(ong.causes, isNotEmpty, reason: ong.name);
      expect(ong.acceptedCategories, isNotEmpty, reason: ong.name);
    }
  });
}
