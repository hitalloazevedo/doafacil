import 'package:flutter/foundation.dart';

import '../models/user/user.dart';

/// Holds which kind of user is using the app, which decides the shell's tabs.
///
/// Provisional: until real authentication exists the role is picked by hand on
/// the profile tab (or set by the mock admin login).
class AppSession extends ChangeNotifier {
  AppSession({this._role = UserType.donor});

  static final shared = AppSession();

  UserType _role;

  UserType get role => _role;

  void setRole(UserType role) {
    if (role == _role) return;
    _role = role;
    notifyListeners();
  }
}
