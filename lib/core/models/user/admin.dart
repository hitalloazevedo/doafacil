import 'user.dart';

/// Platform administrator. Reviews and approves pending ONG registrations.
class Admin extends User {
  final String name;

  Admin({required super.id, required super.email, required this.name});
}
