class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.fullName,
    required this.email,
    required this.roles,
  });

  final String accessToken;
  final String fullName;
  final String email;
  final List<String> roles;

  bool get isAdmin => roles.contains('Admin');

  bool get isTechnician => roles.contains('Technician');

  bool get canAccessPortal => isAdmin || isTechnician;

  String get homeRoute => isAdmin ? '/dashboard' : '/technician/appointments';
}
