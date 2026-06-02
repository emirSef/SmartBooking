import 'package:shared_preferences/shared_preferences.dart';

enum PreferredContactMethod {
  email,
  phone;

  String get label {
    switch (this) {
      case PreferredContactMethod.email:
        return 'Email';
      case PreferredContactMethod.phone:
        return 'Phone';
    }
  }

  String get storageValue => name;

  static PreferredContactMethod fromStored(String? value) {
    if (value == 'phone') {
      return PreferredContactMethod.phone;
    }
    return PreferredContactMethod.email;
  }
}

class ProfilePreferences {
  ProfilePreferences(this._preferences);

  static const _phoneKey = 'profile_phone';
  static const _cityIdKey = 'profile_city_id';
  static const _cityNameKey = 'profile_city_name';
  static const _preferredContactKey = 'profile_preferred_contact';
  static const _notifAppointmentsKey = 'profile_notif_appointments';
  static const _notifPaymentsKey = 'profile_notif_payments';
  static const _notifAiKey = 'profile_notif_ai';
  static const _avatarPathKey = 'profile_avatar_path';

  final SharedPreferences _preferences;

  String? get phone => _preferences.getString(_phoneKey);
  String? get cityId => _preferences.getString(_cityIdKey);
  String? get cityName => _preferences.getString(_cityNameKey);
  String? get avatarPath => _preferences.getString(_avatarPathKey);

  PreferredContactMethod get preferredContact =>
      PreferredContactMethod.fromStored(_preferences.getString(_preferredContactKey));

  bool get appointmentReminders => _preferences.getBool(_notifAppointmentsKey) ?? true;
  bool get paymentNotifications => _preferences.getBool(_notifPaymentsKey) ?? true;
  bool get aiRecommendations => _preferences.getBool(_notifAiKey) ?? false;

  Future<void> saveRegistrationDetails({
    required String phoneNumber,
    required String cityId,
    required String cityName,
  }) async {
    await _preferences.setString(_phoneKey, phoneNumber.trim());
    await _preferences.setString(_cityIdKey, cityId);
    await _preferences.setString(_cityNameKey, cityName);
  }

  Future<void> saveProfileDetails({
    required String phoneNumber,
    required String cityId,
    required String cityName,
    required PreferredContactMethod preferredContact,
  }) async {
    await _preferences.setString(_phoneKey, phoneNumber.trim());
    await _preferences.setString(_cityIdKey, cityId);
    await _preferences.setString(_cityNameKey, cityName);
    await _preferences.setString(_preferredContactKey, preferredContact.storageValue);
  }

  Future<void> setPreferredContact(PreferredContactMethod method) async {
    await _preferences.setString(_preferredContactKey, method.storageValue);
  }

  Future<void> setAppointmentReminders(bool value) async {
    await _preferences.setBool(_notifAppointmentsKey, value);
  }

  Future<void> setPaymentNotifications(bool value) async {
    await _preferences.setBool(_notifPaymentsKey, value);
  }

  Future<void> setAiRecommendations(bool value) async {
    await _preferences.setBool(_notifAiKey, value);
  }

  Future<void> setAvatarPath(String path) async {
    await _preferences.setString(_avatarPathKey, path);
  }

  Future<void> clearAvatarPath() async {
    await _preferences.remove(_avatarPathKey);
  }

  Future<void> clear() async {
    await _preferences.remove(_phoneKey);
    await _preferences.remove(_cityIdKey);
    await _preferences.remove(_cityNameKey);
    await _preferences.remove(_preferredContactKey);
    await _preferences.remove(_notifAppointmentsKey);
    await _preferences.remove(_notifPaymentsKey);
    await _preferences.remove(_notifAiKey);
    await _preferences.remove(_avatarPathKey);
  }
}
