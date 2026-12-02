import 'user.dart';

/// Platform administrator. Reviews and approves pending ONG registrations.
class Admin extends User {
  final String name;

  Admin({required super.id, required super.email, required this.name});

  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String? ?? 'Administrador',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email, 'name': name};
  }
}
