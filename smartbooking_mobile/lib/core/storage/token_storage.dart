import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  TokenStorage(this._preferences);

  static const _tokenKey = 'auth_access_token';
  static const _userNameKey = 'auth_user_name';
  static const _userEmailKey = 'auth_user_email';

  final SharedPreferences _preferences;

  Future<String?> readToken() async {
    return _preferences.getString(_tokenKey);
  }

  Future<void> saveSession({
    required String token,
    required String fullName,
    required String email,
  }) async {
    await _preferences.setString(_tokenKey, token);
    await _preferences.setString(_userNameKey, fullName);
    await _preferences.setString(_userEmailKey, email);
  }

  Future<void> updateUserName(String fullName) async {
    await _preferences.setString(_userNameKey, fullName.trim());
  }

  Future<String?> readUserName() async {
    return _preferences.getString(_userNameKey);
  }

  Future<String?> readUserEmail() async {
    return _preferences.getString(_userEmailKey);
  }

  Future<void> clear() async {
    await _preferences.remove(_tokenKey);
    await _preferences.remove(_userNameKey);
    await _preferences.remove(_userEmailKey);
  }
}
