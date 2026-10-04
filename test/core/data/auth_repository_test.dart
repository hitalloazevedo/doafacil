import 'package:flutter_test/flutter_test.dart';

import 'package:doafacil/core/data/auth_repository.dart';
import 'package:doafacil/core/models/user/admin.dart';

void main() {
  const repository = AuthRepository();

  test('signs in the admin account', () async {
    final user = await repository.signIn(
      email: ' Admin@DoaFacil.com ',
      password: 'admin123',
    );

    expect(user, isA<Admin>());
  });

  test('rejects a wrong password', () async {
    final user = await repository.signIn(
      email: 'admin@doafacil.com',
      password: 'wrong',
    );

    expect(user, isNull);
  });

  test('rejects any other account', () async {
    final user = await repository.signIn(
      email: 'user@example.com',
      password: 'admin123',
    );

    expect(user, isNull);
  });
}
