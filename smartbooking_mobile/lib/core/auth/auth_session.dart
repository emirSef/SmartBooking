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

  bool get isCustomer => roles.contains('Customer');

  String get firstName {
    final parts = fullName.trim().split(' ');
    return parts.isEmpty ? fullName : parts.first;
  }
}
