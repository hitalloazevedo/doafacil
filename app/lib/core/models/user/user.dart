enum UserType { ong, donor, admin }

class User {
  final String id;
  final String email;

  User({required this.id, required this.email});
}
