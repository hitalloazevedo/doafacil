import '../models/user/admin.dart';
import '../models/user/user.dart';

/// Mock sign-in until real authentication exists. Only the built-in admin
/// account is recognised; anything else is rejected.
///
/// These credentials ship inside the app, so they must be replaced by a
/// server-side check before this goes anywhere near production.
class AuthRepository {
  const AuthRepository();

  static const _adminEmail = 'admin@doafacil.com';
  static const _adminPassword = 'admin123';

  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() == _adminEmail &&
        password == _adminPassword) {
      return Admin(id: 'admin-1', email: _adminEmail, name: 'Administrador');
    }
    return null;
  }
}
