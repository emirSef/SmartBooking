import 'dart:convert';

/// Minimal JWT helpers used to validate stored sessions on app start.
class JwtUtils {
  static const _roleClaimKeys = [
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
    'role',
    'roles',
  ];

  static Map<String, dynamic>? decodePayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return null;
    }

    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      return payload is Map<String, dynamic> ? payload : null;
    } catch (_) {
      return null;
    }
  }

  static bool isExpired(String token) {
    final payload = decodePayload(token);
    if (payload == null) {
      return true;
    }

    final exp = payload['exp'];
    if (exp is! num) {
      return true;
    }

    final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
    return !expiry.isAfter(DateTime.now().toUtc());
  }

  static List<String> extractRoles(String token) {
    final payload = decodePayload(token);
    if (payload == null) {
      return const [];
    }

    for (final key in _roleClaimKeys) {
      final value = payload[key];
      if (value is String && value.isNotEmpty) {
        return [value];
      }
      if (value is List) {
        return value.map((role) => role.toString()).toList();
      }
    }

    return const [];
  }
}
