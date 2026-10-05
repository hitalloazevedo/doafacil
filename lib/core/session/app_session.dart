import 'package:flutter/foundation.dart';

import '../models/user/user.dart';

/// Holds which kind of user is using the app, which decides the shell's tabs.
///
/// Provisional: until real authentication exists the role is picked by hand on
/// the profile tab (or set by the mock admin login).
class AppSession extends ChangeNotifier {
  AppSession({this._role = UserType.donor, this._currentOngId = mockOngId});

  static final shared = AppSession();

  /// Mock ONG used when the role is [UserType.ong] (Prato Cheio in ongs.json).
  static const mockOngId = 'prato-cheio';

  UserType _role;
  final String _currentOngId;

  UserType get role => _role;

  /// Id of the ONG "logged in" when [role] is [UserType.ong].
  String get currentOngId => _currentOngId;

  void setRole(UserType role) {
    if (role == _role) return;
    _role = role;
    notifyListeners();
  }
}
