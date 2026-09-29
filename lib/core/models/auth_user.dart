enum UserType {
  ong, 
  person,
  pending 
} 

class AuthUser {
  const AuthUser({
    required this.uid, 
    required this.email,
    required this.password,  
    this.userType = UserType.pending,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
     return AuthUser(
      uid: json['uid'] as String, 
      email: json['id'] as String, 
      password: json['password'] as String 
     );
  }

  final String uid; 
  final String email; 
  final String password;
  final UserType userType;  
} 